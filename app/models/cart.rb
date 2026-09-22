class Cart < ApplicationRecord
  belongs_to :store
  has_many :cart_items, dependent: :destroy

  def subtotal_cents
    cart_items.sum(&:total_cents)
  end

  def item_count
    cart_items.sum(:quantity)
  end
end
