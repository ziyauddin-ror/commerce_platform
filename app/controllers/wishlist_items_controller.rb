class WishlistItemsController < ApplicationController
  def create
    product = current_store.products.published.find(params[:product_id])
    if current_customer
      current_customer.wishlist_items.find_or_create_by!(product: product)
    else
      session[:wishlist_product_ids] = (Array(session[:wishlist_product_ids]).map(&:to_i) + [product.id]).uniq
    end
    redirect_back fallback_location: wishlist_path, notice: "Saved to your wishlist."
  end

  def destroy
    if current_customer
      current_customer.wishlist_items.find(params[:id]).destroy!
    else
      product = current_store.products.find(params[:id])
      session[:wishlist_product_ids] = Array(session[:wishlist_product_ids]).map(&:to_i) - [product.id]
    end
    redirect_to wishlist_path, notice: "Removed from your wishlist."
  end
end
