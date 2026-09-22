class CouponTarget < ApplicationRecord
  belongs_to :coupon
  belongs_to :product, optional: true
  belongs_to :product_variant, optional: true
  belongs_to :collection, optional: true

  validate :one_target
  validate :same_store

  def matches?(item)
    return item[:product_id] == product_id if product_id
    return item[:variant_id] == product_variant_id if product_variant_id
    return Array(item[:collection_ids]).include?(collection_id) if collection_id

    Array(item[:tags]).include?(tag)
  end

  private

  def one_target
    selected = [product_id, product_variant_id, collection_id, tag.presence].compact
    errors.add(:base, "Choose exactly one coupon target") unless selected.length == 1
  end

  def same_store
    target_store_id = product&.store_id || product_variant&.product&.store_id || collection&.store_id
    return if target_store_id.nil? || coupon.nil? || target_store_id == coupon.store_id

    errors.add(:base, "Coupon target must belong to the same store")
  end
end
