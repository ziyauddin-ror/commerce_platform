class Product < ApplicationRecord
  include PgSearch::Model
  include ValidatedMedia

  belongs_to :store
  has_many :product_options, dependent: :destroy
  has_one :inventory_source, dependent: :restrict_with_error
  has_many :product_variants, dependent: :destroy
  has_many_attached :images
  has_many_attached :videos
  has_many :section_products, dependent: :destroy
  has_many :collection_products, dependent: :destroy
  has_many :collections, through: :collection_products
  has_many :product_recommendations, dependent: :destroy
  has_many :recommended_products, through: :product_recommendations, source: :recommended_product
  has_many :inverse_recommendations, class_name: "ProductRecommendation", foreign_key: :recommended_product_id, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy
  has_many :reviews, dependent: :destroy

  validates :title, :slug, presence: true
  validates :slug, uniqueness: { scope: :store_id }
  validates :image_size, inclusion: { in: ["cover", "contain", "300% 100%"] }
  validates :image_position, inclusion: { in: ["left center", "center", "right center"] }
  validate -> { validate_media(images) }
  validate -> { validate_media(videos, allow_video: true) }

  def attributes_text
    attributes_data.map { |name, value| "#{name}: #{value}" }.join("\n")
  end

  def attributes_text=(text)
    self.attributes_data = text.to_s.lines.each_with_object({}) do |line, details|
      name, value = line.strip.split(":", 2)
      details[name.strip] = value.strip if name.present? && value.present?
    end
  end

  def tags_text
    tags.join(", ")
  end

  def tags_text=(text)
    self.tags = text.to_s.split(",").map(&:strip).reject(&:blank?).uniq
  end

  scope :published, -> { where(status: "published") }
  pg_search_scope :search_catalog, against: [:title, :description],
                                   using: { tsearch: { prefix: true } }
end
