class CollectionProduct < ApplicationRecord
  belongs_to :collection
  belongs_to :product
  validates :product_id, uniqueness: { scope: :collection_id }
  validate :same_store

  private

  def same_store
    return if collection.nil? || product.nil? || collection.store_id == product.store_id

    errors.add(:product, "must belong to the collection's store")
  end
end
