module Checkout
  class PlaceOrder
    class Unavailable < StandardError; end

    def initialize(store:, cart:, attributes:, coupon_codes: nil, customer: nil)
      @store = store
      @cart = cart
      @attributes = attributes
      @coupon_codes = coupon_codes
      @customer = customer
    end

    def call
      Order.transaction do
        raise Unavailable, "Cash on delivery is unavailable for this store." unless @store.cod_enabled?
        @cart.lock!
        raise Unavailable, "Your cart is empty." unless @cart.store_id == @store.id && @cart.cart_items.exists?

        items = @cart.cart_items.includes(:product_variant, :bundle).to_a
        bundles = items.filter_map(&:bundle).uniq.sort_by(&:id)
        bundles.each(&:lock!)
        bundle_items = bundles.index_with { |bundle| bundle.bundle_items.to_a }
        variant_ids = items.filter_map(&:product_variant_id) + bundle_items.values.flatten.map(&:product_variant_id)
        variants = variant_ids.uniq.sort.index_with do |id|
          ProductVariant.joins(:product).where(products: { store_id: @store.id })
            .includes(:product_option_values, product: [:product_options, :inventory_source, :collections])
            .find(id).tap(&:lock!)
        end
        required_stock = Hash.new(0)
        snapshots = items.map do |item|
          if item.bundle
            bundle = item.bundle
            raise Unavailable, "#{bundle.title} is unavailable." unless bundle.store_id == @store.id && bundle.available_now?
            bundle_items.fetch(bundle).each { |part| required_stock[part.product_variant_id] += part.quantity * item.quantity }
            { bundle: bundle, product_title: bundle.title, sku: "BUNDLE-#{bundle.id}",
              option_summary: bundle_items.fetch(bundle).map { |part| "#{variants.fetch(part.product_variant_id).product.title} × #{part.quantity}" }.join(" / "),
              price_cents: bundle.price_cents, quantity: item.quantity, product_id: nil,
              variant_id: nil, collection_ids: [], tags: [] }
          else
            variant = variants.fetch(item.product_variant_id)
            required_stock[variant.id] += item.quantity
            { product_variant: variant, product_title: variant.product.title, sku: variant.sku,
              option_summary: variant.product_option_values.map(&:value).join(" / "),
              price_cents: variant.price_cents, quantity: item.quantity, product_id: variant.product_id,
              variant_id: variant.id, collection_ids: variant.product.collection_ids, tags: variant.product.tags }
          end
        end
        demand = Inventory::Demand.new(quantities: required_stock.transform_keys { |id| variants.fetch(id) })
        demand.lock_sources!
        raise Unavailable, "An item is no longer available in that quantity." unless demand.available?
        snapshots.each { |line| line[:price_cents] = demand.price_for(line[:product_variant]) if line[:product_variant] }
        subtotal_cents = snapshots.sum { |line| line[:price_cents] * line[:quantity] }

        delivery = @store.delivery_for(@attributes["postcode"])
        raise Unavailable, "Delivery is unavailable for this pincode." unless delivery && delivery[:serviceable]
        raise Unavailable, "Cash on delivery is unavailable for this pincode." unless delivery[:cod_available]
        shipping_fee_cents = @store.shipping_fee_cents(subtotal_cents: subtotal_cents,
          postcode: @attributes["postcode"], payment_mode: "cod")
        order_items = snapshots.map do |line|
          line.slice(:product_id, :variant_id, :collection_ids, :tags, :price_cents, :quantity)
        end
        promotion = Promotions::Calculator.new(store: @store, codes: @coupon_codes,
          subtotal_cents: subtotal_cents, shipping_fee_cents: shipping_fee_cents,
          email: @attributes["customer_email"], payment_mode: "cod",
          order_items: order_items, lock: true).call
        discount_cents = promotion.discount_cents
        order = @store.orders.create!(@attributes.merge(
          payment_mode: "cod",
          customer: @customer,
          coupon: promotion.coupons.first,
          subtotal_cents: subtotal_cents,
          shipping_fee_cents: shipping_fee_cents,
          discount_cents: discount_cents,
          total_cents: subtotal_cents + shipping_fee_cents - discount_cents
        ))
        promotion.coupons.each do |coupon|
          coupon.coupon_redemptions.create!(order: order, customer_email: order.customer_email.downcase.strip)
        end

        snapshots.each do |line|
          order.order_items.create!(
            store: @store,
            product_variant: line[:product_variant], bundle: line[:bundle],
            product_title: line[:product_title], sku: line[:sku],
            option_summary: line[:option_summary], unit_price_cents: line[:price_cents],
            quantity: line[:quantity], total_cents: line[:price_cents] * line[:quantity]
          )
        end
        demand.consume!(order: order)
        @cart.destroy!
        order
      end
    rescue Promotions::Calculator::Invalid => error
      raise Unavailable, error.message
    rescue Inventory::Demand::Unavailable => error
      raise Unavailable, error.message
    end
  end
end
