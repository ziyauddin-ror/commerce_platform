class AccountOrdersController < ApplicationController
  before_action :require_customer!
  before_action :set_order

  def show
    @items = @order.order_items
  end

  def reorder
    cart = ensure_cart
    Cart.transaction do
      cart.with_lock do
        @order.order_items.each do |order_item|
          variant = order_item.product_variant
          bundle = order_item.bundle
          next if variant.nil? && bundle.nil?

          item = cart.cart_items.find_or_initialize_by(product_variant: variant, bundle: bundle)
          item.store = current_store
          item.quantity = (item.new_record? ? 0 : item.quantity) + order_item.quantity
          item.save!
        end
      end
    end
    redirect_to cart_path, notice: "Items added to your cart."
  rescue ActiveRecord::RecordInvalid => error
    redirect_to account_order_path(@order), alert: error.record.errors.full_messages.to_sentence
  end

  private

  def set_order
    @order = current_customer.orders.find(params[:id])
  end
end
