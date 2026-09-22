class StorefrontController < ApplicationController
  def delivery_check
    delivery = current_store.delivery_for(params[:postcode])
    return render json: { message: "Enter a six-digit pincode." }, status: :unprocessable_entity unless delivery

    shipping_fee_cents = if params[:subtotal_cents].present?
      current_store.shipping_fee_cents(subtotal_cents: [params[:subtotal_cents].to_i, 0].max,
        postcode: params[:postcode], payment_mode: "cod")
    else
      delivery[:cod_shipping_fee_cents]
    end

    render json: {
      serviceable: delivery[:serviceable], cod_available: delivery[:cod_available],
      cod_shipping_fee_cents: shipping_fee_cents,
      processing_days: delivery[:processing_days]
    }
  end

  def home
    @sections = current_store.page_sections.where(page_key: "home").visible_now.order(:position, :id)
  end

  def shop
    page_key = request.path == search_path ? "search" : "shop"
    @sections = current_store.page_sections.where(page_key: page_key).visible_now.order(:position, :id)
    @collections = current_store.collections.where(active: true).order(:position, :title)
    filter_options = ProductOption.joins(:product)
      .where(products: { store_id: current_store.id, status: "published" })
      .includes(:product_option_values).distinct.order(:name)
    @filter_groups = filter_options.group_by(&:name).transform_values do |options|
      options.flat_map(&:product_option_values).select(&:active?).map(&:value).uniq.sort
    end
    @tags = current_store.products.published.pluck(:tags).flatten.uniq.sort
    products = current_store.products.published
    products = products.search_catalog(params[:q].strip) if params[:q].present?
    if params[:collection].present?
      @collection = @collections.find_by(slug: params[:collection])
      products = products.joins(:collection_products).where(collection_products: { collection_id: @collection.id }) if @collection
    end
    products = products.where("? = ANY(products.tags)", params[:tag]) if params[:tag].present?
    if params[:filters].respond_to?(:each_pair)
      params[:filters].each_pair do |option_name, value|
        next if value.blank? || !@filter_groups.fetch(option_name, []).include?(value)

        matching_ids = ProductVariantValue.joins(product_option_value: { product_option: :product })
          .where(products: { store_id: current_store.id }, product_options: { name: option_name },
                 product_option_values: { value: value }).select("products.id")
        products = products.where(id: matching_ids)
      end
    end
    if params[:availability] == "in_stock"
      products = products.joins(:product_variants).where(product_variants: { active: true })
                         .where("product_variants.stock_quantity > 0 OR (product_variants.inventory_strategy != 'unit' AND EXISTS (SELECT 1 FROM inventory_sources WHERE inventory_sources.product_id = products.id AND inventory_sources.store_id = products.store_id AND (inventory_sources.sealed_bottles > 0 OR inventory_sources.open_ml > 0)))").distinct
    end
    if params[:min_price].present?
      products = products.where(id: ProductVariant.where("price_cents >= ?", params[:min_price].to_i * 100).select(:product_id))
    end
    if params[:max_price].present?
      products = products.where(id: ProductVariant.where("price_cents <= ?", params[:max_price].to_i * 100).select(:product_id))
    end
    @total_count = products.count
    @page = [params[:page].to_i, 1].max
    @total_pages = (@total_count / 12.0).ceil
    ordering = case params[:sort]
    when "price_asc" then "(SELECT MIN(price_cents) FROM product_variants WHERE product_variants.product_id = products.id) ASC NULLS LAST"
    when "price_desc" then "(SELECT MIN(price_cents) FROM product_variants WHERE product_variants.product_id = products.id) DESC NULLS LAST"
    else "products.created_at DESC"
    end
    @products = products.includes(:product_variants).with_attached_images.order(Arel.sql(ordering)).limit(12).offset((@page - 1) * 12)
  end

  def collection
    @collection = current_store.collections.where(active: true).find_by!(slug: params[:slug])
    params[:collection] = @collection.slug
    shop
    render :shop
  end

  def product
    @sections = current_store.page_sections.where(page_key: "product").visible_now.order(:position, :id)
    @product = current_store.products.published.includes(
      product_variants: :product_option_values, product_options: :product_option_values
    ).with_attached_images.with_attached_videos.find_by!(slug: params[:slug])
    @variants = @product.product_variants.select do |variant|
      variant.active? && variant.product_option_values.length == @product.product_options.length &&
        variant.product_option_values.all?(&:active?)
    end.sort_by(&:current_price_cents)
    @selected_variant = @variants.find { |variant| variant.available_quantity.positive? } || @variants.first
    @variants_data = @variants.map do |variant|
      {
        id: variant.id,
        price_cents: variant.current_price_cents,
        compare_at_price_cents: variant.compare_at_price_cents,
        stock_quantity: variant.available_quantity,
        image_url: variant.image.attached? ? url_for(variant.image) : nil,
        option_value_ids: variant.product_option_values.map(&:id)
      }
    end
    @related_products = Catalog::Recommendations.new(store: current_store, product: @product).call
    @reviews = current_store.reviews.approved.where(product: @product).includes(:customer).order(created_at: :desc).limit(20)
    @can_review = current_customer && current_customer.orders.joins(order_items: { product_variant: :product })
      .where(products: { id: @product.id }, status: "delivered").exists?
  end

  def bundle
    @bundle = current_store.bundles.available_now.includes(bundle_items: { product_variant: :product })
                           .with_attached_images.find_by!(slug: params[:slug])
    @sections = current_store.page_sections.where(page_key: "bundle").visible_now.order(:position, :id)
  end

  def bundles
    @sections = current_store.page_sections.where(page_key: "bundle").visible_now.order(:position, :id)
    @bundles = current_store.bundles.available_now.with_attached_images.order(:position, :id).limit(48)
  end

  def static_page
    @page = current_store.static_pages.where(active: true).find_by!(slug: params[:slug])
    @sections = @page.page_sections.visible_now.order(:position, :id)
  end
end
