class ProductVariantValue < ApplicationRecord
  belongs_to :product_variant
  belongs_to :product_option_value

  validates :product_option_value_id, uniqueness: { scope: :product_variant_id }
  validate :option_value_belongs_to_product

  private

  def option_value_belongs_to_product
    return if product_variant.nil? || product_option_value.nil?
    return if product_variant.product_id == product_option_value.product_option.product_id

    errors.add(:product_option_value, "must belong to the variant's product")
  end
end
