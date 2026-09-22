class SectionCollection < ApplicationRecord
  belongs_to :page_section
  belongs_to :collection
  validates :collection_id, uniqueness: { scope: :page_section_id }
  validate :same_store

  private

  def same_store
    return if page_section.nil? || collection.nil? || page_section.store_id == collection.store_id

    errors.add(:collection, "must belong to the section's store")
  end
end
