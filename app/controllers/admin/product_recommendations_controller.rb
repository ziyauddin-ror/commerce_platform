class Admin::ProductRecommendationsController < Admin::BaseController
  before_action :set_product

  def edit
    @products = current_store.products.where.not(id: @product.id).order(:title)
  end

  def update
    ids = Array(params[:recommended_product_ids]).reject(&:blank?).map(&:to_i).uniq
    products = current_store.products.where(id: ids).where.not(id: @product.id).index_by(&:id)
    if products.length != ids.length
      return redirect_to edit_admin_product_recommendations_path(@product), alert: "Choose products from this store."
    end

    ProductRecommendation.transaction do
      @product.product_recommendations.destroy_all
      ids.each_with_index do |id, index|
        @product.product_recommendations.create!(recommended_product: products.fetch(id), position: index)
      end
    end
    redirect_to admin_product_path(@product), notice: "Recommendations saved."
  end

  private

  def set_product
    @product = current_store.products.find(params[:product_id])
  end
end
