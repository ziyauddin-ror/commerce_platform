class ReviewsController < ApplicationController
  before_action :require_customer!

  def create
    product = current_store.products.published.find(params[:product_id])
    unless current_customer.orders.joins(order_items: { product_variant: :product })
                          .where(products: { id: product.id }, status: "delivered").exists?
      return redirect_to product_path(product.slug), alert: "Reviews are available after delivery."
    end

    review = current_store.reviews.new(review_params.merge(product: product, customer: current_customer))
    if review.save
      redirect_to product_path(product.slug), notice: "Review submitted for approval."
    else
      redirect_to product_path(product.slug), alert: review.errors.full_messages.to_sentence
    end
  end

  private

  def review_params
    params.require(:review).permit(:rating, :title, :body)
  end
end
