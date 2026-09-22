class ProductOptionValue < ApplicationRecord
  belongs_to :product_option
  has_many :product_variant_values, dependent: :restrict_with_error

  validates :value, presence: true, uniqueness: { scope: :product_option_id }
end
