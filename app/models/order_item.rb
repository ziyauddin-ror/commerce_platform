class OrderItem < ApplicationRecord
  belongs_to :store
  belongs_to :order
  belongs_to :product_variant, optional: true
  belongs_to :bundle, optional: true

  validates :product_title, :sku, presence: true
  validates :unit_price_cents, :total_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validate :one_merchandise
  validate :same_store

  private

  def one_merchandise
    errors.add(:base, "Choose one product or bundle") if product_variant.present? == bundle.present?
  end

  def same_store
    return if store.nil? || order.nil?
    merchandise_store_id = bundle ? bundle.store_id : product_variant&.product&.store_id
    return if store.id == order.store_id && store.id == merchandise_store_id

    errors.add(:base, "Order item must belong to the same store")
  end
end
