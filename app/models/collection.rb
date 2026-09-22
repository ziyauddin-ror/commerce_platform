class Collection < ApplicationRecord
  include ValidatedMedia
  belongs_to :store
  has_many :collection_products, dependent: :destroy
  has_many :products, through: :collection_products
  has_one_attached :image
  has_many :section_collections, dependent: :destroy

  validates :title, :slug, presence: true
  validates :slug, uniqueness: { scope: :store_id }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate -> { validate_media(image) }
end
