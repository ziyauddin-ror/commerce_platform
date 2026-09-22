class CheckoutsController < ApplicationController
  before_action :require_items, only: [:show, :create]

  def show
    @sections = current_store.page_sections.where(page_key: "checkout").visible_now.order(:position, :id)
    @order = current_store.orders.new
    if current_customer
      @order.customer_name = current_customer.name
      @order.customer_email = current_customer.email
      @order.customer_phone = current_customer.phone
    end
    prepare_totals
  end

  def create
    @sections = current_store.page_sections.where(page_key: "checkout").visible_now.order(:position, :id)
    order = Checkout::PlaceOrder.new(
      store: current_store, cart: current_cart, attributes: order_params.to_h,
      coupon_codes: session[:coupon_codes], customer: current_customer
    ).call
    session.delete(:cart_id)
    session.delete(:coupon_codes)
    session[:last_order_id] = order.id
    redirect_to order_confirmation_path
  rescue ActiveRecord::RecordInvalid => error
    @order = error.record.is_a?(Order) ? error.record : current_store.orders.new(order_params)
    @order.errors.add(:base, error.message) unless error.record.is_a?(Order)
    prepare_totals
    render :show, status: :unprocessable_entity
  rescue Checkout::PlaceOrder::Unavailable => error
    redirect_to(error.message.match?(/coupon/i) ? checkout_path : cart_path, alert: error.message)
  end

  def confirmation
    @order = current_store.orders.find_by!(id: session[:last_order_id])
  end

  def apply_coupon
    codes = params[:coupon_code].to_s.split(/[\s,]+/).map(&:upcase).reject(&:blank?).uniq
    if codes.empty?
      session.delete(:coupon_codes)
      return redirect_to checkout_path, notice: "Coupon removed."
    end
    if current_store.coupons.where(code: codes, active: true).count == codes.length
      session[:coupon_codes] = codes
      redirect_to checkout_path, notice: "Coupon added. Final eligibility is checked when you place the order."
    else
      redirect_to checkout_path, alert: "Coupon not found."
    end
  end

  private

  def require_items
    return redirect_to cart_path, alert: "Cash on delivery is unavailable." unless current_store.cod_enabled?
    return if current_cart&.cart_items&.exists?

    redirect_to cart_path, alert: "Your cart is empty."
  end

  def prepare_totals
    @items = current_cart.cart_items.includes(product_variant: [:product, :product_option_values], bundle: :bundle_items)
    @subtotal_cents = @items.sum(&:total_cents)
    @shipping_fee_cents = current_store.shipping_fee_cents(subtotal_cents: @subtotal_cents,
      postcode: @order.postcode, payment_mode: "cod")
    @coupon_code = Array(session[:coupon_codes]).join(", ")
    order_items = @items.map do |item|
      product = item.product_variant&.product
      { product_id: product&.id, variant_id: item.product_variant_id,
        collection_ids: product&.collection_ids || [], tags: product&.tags || [],
        price_cents: item.bundle ? item.bundle.price_cents : item.product_variant.current_price_cents, quantity: item.quantity }
    end
    @estimated_discount_cents = Promotions::Calculator.new(store: current_store,
      codes: session[:coupon_codes], subtotal_cents: @subtotal_cents,
      shipping_fee_cents: @shipping_fee_cents, email: @order.customer_email,
      payment_mode: "cod", order_items: order_items).call.discount_cents
  rescue Promotions::Calculator::Invalid
    @estimated_discount_cents = 0
  end

  def order_params
    permitted = params.require(:order).permit(
      :customer_name, :customer_email, :customer_phone,
      :address_line_1, :address_line_2, :city, :state, :postcode
    )
    permitted[:customer_email] = current_customer.email if current_customer
    permitted
  end
end
