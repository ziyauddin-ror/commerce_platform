class CartItemsController < ApplicationController
  before_action :load_item, only: [:update, :destroy]

  def create
    if params[:bundle_id].present?
      bundle = current_store.bundles.available_now.find(params[:bundle_id])
      quantity = params[:quantity].to_i
      return redirect_to(bundle_path(bundle.slug), alert: "Choose a valid quantity.") if quantity <= 0

      cart = ensure_cart
      cart.with_lock do
        @item = cart.cart_items.find_or_initialize_by(bundle: bundle)
        @item.store = current_store
        @item.quantity = (@item.new_record? ? 0 : @item.quantity) + quantity
        @item.save
      end
      return redirect_to cart_path, notice: "Added to your cart." if @item.errors.empty?

      return redirect_to bundle_path(bundle.slug), alert: @item.errors.full_messages.to_sentence
    end

    variant = ProductVariant.joins(:product)
                            .where(products: { store_id: current_store.id, status: "published" }, active: true)
                            .find(params[:variant_id])
    return redirect_to(product_path(variant.product.slug), alert: "This option is unavailable.") unless variant.purchasable?
    quantity = params[:quantity].to_i
    return redirect_to(product_path(variant.product.slug), alert: "Choose a valid quantity.") if quantity <= 0

    cart = ensure_cart
    cart.with_lock do
      @item = cart.cart_items.find_or_initialize_by(product_variant: variant)
      @item.store = current_store
      @item.quantity = (@item.new_record? ? 0 : @item.quantity) + quantity
      @item.save
    end

    if @item.errors.empty?
      redirect_to cart_path, notice: "Added to your cart."
    else
      redirect_to product_path(variant.product.slug), alert: @item.errors.full_messages.to_sentence
    end
  end

  def update
    @item.quantity = params[:quantity].to_i
    if @item.save
      redirect_to cart_path, notice: "Cart updated."
    else
      redirect_to cart_path, alert: @item.errors.full_messages.to_sentence
    end
  end

  def destroy
    @item.destroy!
    redirect_to cart_path, notice: "Item removed."
  end

  private

  def load_item
    @item = current_cart&.cart_items&.find(params[:id])
    raise ActiveRecord::RecordNotFound if @item.nil?
  end
end
