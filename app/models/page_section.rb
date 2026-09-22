class PageSection < ApplicationRecord
  include ValidatedMedia
  PAGE_KEYS = %w[home shop product bundle cart checkout wishlist account search static].freeze
  MODULE_TYPES = %w[hero_banner promo_banner collection_grid product_grid featured_product_rail bundle_rail trust_strip rich_text image_text brand_strip related_products newsletter social_links].freeze

  belongs_to :store
  belongs_to :static_page, optional: true
  has_one_attached :desktop_media
  has_one_attached :mobile_media
  has_many :section_products, dependent: :destroy
  has_many :products, through: :section_products
  has_many :section_bundles, dependent: :destroy
  has_many :bundles, through: :section_bundles
  has_many :section_collections, dependent: :destroy
  has_many :collections, through: :section_collections

  validates :page_key, inclusion: { in: PAGE_KEYS }
  validates :module_type, inclusion: { in: MODULE_TYPES }
  validates :region, inclusion: { in: %w[before after] }
  validates :spacing, inclusion: { in: %w[compact standard spacious] }
  validates :mobile_behavior, inclusion: { in: %w[show hide] }
  validates :position, :item_count, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :valid_schedule
  validate :safe_cta_url
  validate :valid_static_page
  validate -> { validate_media(desktop_media, allow_video: true) }
  validate -> { validate_media(mobile_media, allow_video: true) }

  scope :visible_now, -> {
    where(enabled: true).where("starts_at IS NULL OR starts_at <= ?", Time.current)
      .where("ends_at IS NULL OR ends_at >= ?", Time.current)
  }

  def selected_products
    manually_selected = products.published.includes(:product_variants).with_attached_images
                      .order("section_products.position ASC").limit(item_count)
    return manually_selected if manually_selected.exists?

    store.products.published.includes(:product_variants).with_attached_images.order(created_at: :desc).limit(item_count)
  end

  def selected_bundles
    manually_selected = bundles.available_now.with_attached_images
                             .order("section_bundles.position ASC").limit(item_count)
    return manually_selected if manually_selected.exists?

    store.bundles.available_now.where(featured: true).with_attached_images.order(:position, :id).limit(item_count)
  end

  def selected_collections
    manually_selected = collections.where(active: true).with_attached_image
                             .order("section_collections.position ASC").limit(item_count)
    return manually_selected if manually_selected.exists?

    store.collections.where(active: true).with_attached_image.order(:position, :id).limit(item_count)
  end

  private

  def valid_schedule
    return if starts_at.blank? || ends_at.blank? || ends_at > starts_at

    errors.add(:ends_at, "must be after the start")
  end

  def safe_cta_url
    return if cta_url.blank? || cta_url.start_with?("/") && !cta_url.start_with?("//")
    return if cta_url.match?(/\Ahttps:\/\//i)

    errors.add(:cta_url, "must be a site path or HTTPS URL")
  end

  def valid_static_page
    if page_key == "static" && static_page.nil?
      errors.add(:static_page, "is required for static sections")
    elsif static_page && static_page.store_id != store_id
      errors.add(:static_page, "must belong to this store")
    elsif page_key != "static" && static_page
      errors.add(:static_page, "is only used for static sections")
    end
  end
end
