class Review < ApplicationRecord
  STATUSES = %w[pending approved rejected].freeze

  belongs_to :store
  belongs_to :product
  belongs_to :customer

  validates :body, presence: true
  validates :rating, numericality: { only_integer: true, in: 1..5 }
  validates :status, inclusion: { in: STATUSES }
  validates :customer_id, uniqueness: { scope: :product_id }
  validate :same_store

  scope :approved, -> { where(status: "approved") }

  private

  def same_store
    return if store.nil? || product.nil? || customer.nil?
    return if product.store_id == store.id && customer.store_id == store.id

    errors.add(:base, "Review must belong to one store")
  end
end
