class ProductRecommendation < ApplicationRecord
  belongs_to :product
  belongs_to :recommended_product, class_name: "Product"
  validates :recommended_product_id, uniqueness: { scope: :product_id }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :valid_target

  private

  def valid_target
    return if product.nil? || recommended_product.nil?
    errors.add(:recommended_product, "must belong to the same store") if product.store_id != recommended_product.store_id
    errors.add(:recommended_product, "cannot be the same product") if product.id == recommended_product.id
  end
end
