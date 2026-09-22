class WishlistItem < ApplicationRecord
  belongs_to :customer
  belongs_to :product
  validates :product_id, uniqueness: { scope: :customer_id }
  validate :same_store

  private

  def same_store
    return if customer.nil? || product.nil? || customer.store_id == product.store_id

    errors.add(:product, "must belong to the customer's store")
  end
end
