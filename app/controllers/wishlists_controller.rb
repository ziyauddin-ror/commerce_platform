class WishlistsController < ApplicationController
  def show
    @sections = current_store.page_sections.where(page_key: "wishlist").visible_now.order(:position, :id)
    if current_customer
      @items = current_customer.wishlist_items.includes(product: [:product_variants, { images_attachments: :blob }])
    else
      @items = current_store.products.published.where(id: Array(session[:wishlist_product_ids]).map(&:to_i))
                            .includes(:product_variants).with_attached_images
    end
  end
end
