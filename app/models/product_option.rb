class ProductOption < ApplicationRecord
  belongs_to :product
  has_many :product_option_values, dependent: :destroy

  validates :name, presence: true, uniqueness: { scope: :product_id }
  validate :product_has_at_most_three_options, on: :create

  private

  def product_has_at_most_three_options
    errors.add(:base, "Products can have at most three options") if product&.product_options&.count.to_i >= 3
  end
end
