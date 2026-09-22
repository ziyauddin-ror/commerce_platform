module Catalog
  class Recommendations
    def initialize(store:, product:)
      @store = store
      @product = product
    end

    def call
      limit = @store.recommendation_count
      return [] if limit.zero?

      pinned = @product.recommended_products.published.includes(:product_variants)
                       .with_attached_images.order("product_recommendations.position ASC").limit(limit).to_a
      pinned = available_only(pinned)
      return pinned.first(limit) unless @store.recommendation_fallback_enabled? && pinned.length < limit

      ids = [@product.id] + pinned.map(&:id)
      matching_ids = []
      if @product.tags.any?
        matching_ids += @store.products.published.where("tags && ARRAY[?]::varchar[]", @product.tags).pluck(:id)
      end
      collection_ids = @product.collection_ids
      if collection_ids.any?
        matching_ids += CollectionProduct.joins(:collection).where(collection_id: collection_ids)
                                         .where(collections: { store_id: @store.id }).pluck(:product_id)
      end
      fallback = @store.products.published.where(id: matching_ids.uniq - ids)
                       .includes(:product_variants).with_attached_images.order(created_at: :desc).limit(limit * 2).to_a
      (pinned + available_only(fallback)).first(limit)
    end

    private

    def available_only(products)
      return products unless @store.recommendation_exclude_unavailable?

      products.select { |product| product.product_variants.any?(&:purchasable?) }
    end
  end
end
