class BundleItem < ApplicationRecord
  belongs_to :bundle
  belongs_to :product_variant
  validates :product_variant_id, uniqueness: { scope: :bundle_id }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :same_store

  private

  def same_store
    return if bundle.nil? || product_variant.nil? || bundle.store_id == product_variant.product.store_id

    errors.add(:product_variant, "must belong to the bundle's store")
  end
end
