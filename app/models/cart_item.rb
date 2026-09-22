class CartItem < ApplicationRecord
  belongs_to :store
  belongs_to :cart
  belongs_to :product_variant, optional: true
  belongs_to :bundle, optional: true

  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validate :one_merchandise
  validate :same_store
  validate :stock_available

  def total_cents
    quantity * (bundle ? bundle.price_cents : product_variant.current_price_cents)
  end

  private

  def one_merchandise
    errors.add(:base, "Choose one product or bundle") if product_variant.present? == bundle.present?
  end

  def same_store
    return if store.nil? || cart.nil?
    merchandise_store_id = bundle ? bundle.store_id : product_variant&.product&.store_id
    return if cart.store_id == store.id && merchandise_store_id == store.id

    errors.add(:base, "Cart item must belong to the same store")
  end

  def stock_available
    return if quantity.nil?
    return if bundle ? bundle.purchasable?(quantity) : product_variant && product_variant.purchasable? && quantity <= product_variant.available_quantity

    errors.add(:quantity, "exceeds available stock")
  end
end
