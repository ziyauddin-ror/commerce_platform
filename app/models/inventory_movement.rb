class InventoryMovement < ApplicationRecord
  belongs_to :store
  belongs_to :inventory_source, optional: true
  belongs_to :product_variant, optional: true
  belongs_to :order, optional: true
  belongs_to :admin_user, optional: true

  validates :change_amount, :balance_after, :unit, :reason, presence: true
  validates :balance_after, numericality: { greater_than_or_equal_to: 0 }
  validate :same_store

  private

  def same_store
    ids = [inventory_source&.store_id, product_variant&.product&.store_id, order&.store_id, admin_user&.store_id].compact
    errors.add(:base, "Inventory movement must belong to one store") if ids.any? { |id| id != store_id }
  end
end
