class CartsController < ApplicationController
  def show
    @sections = current_store.page_sections.where(page_key: "cart").visible_now.order(:position, :id)
    @items = current_cart&.cart_items&.includes(product_variant: [:product, :product_option_values], bundle: :images_attachments) || []
    @subtotal_cents = @items.sum(&:total_cents)
  end
end
