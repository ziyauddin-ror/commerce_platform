class StaticPage < ApplicationRecord
  belongs_to :store
  has_many :page_sections, dependent: :destroy
  validates :title, :slug, presence: true
  validates :slug, uniqueness: { scope: :store_id }
end
