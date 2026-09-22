class SectionBundle < ApplicationRecord
  belongs_to :page_section
  belongs_to :bundle
  validates :bundle_id, uniqueness: { scope: :page_section_id }
  validate :same_store

  private

  def same_store
    return if page_section.nil? || bundle.nil? || page_section.store_id == bundle.store_id

    errors.add(:bundle, "must belong to the section's store")
  end
end
