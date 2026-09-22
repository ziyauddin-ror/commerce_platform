class SectionProduct < ApplicationRecord
  belongs_to :page_section
  belongs_to :product

  validates :product_id, uniqueness: { scope: :page_section_id }
  validate :same_store

  private

  def same_store
    return if page_section.nil? || product.nil? || page_section.store_id == product.store_id

    errors.add(:product, "must belong to the section's store")
  end
end
