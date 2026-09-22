class Bundle < ApplicationRecord
  include ValidatedMedia
  belongs_to :store
  has_many :bundle_items, dependent: :destroy
  has_many :product_variants, through: :bundle_items
  has_many :cart_items, dependent: :restrict_with_error
  has_many :order_items, dependent: :restrict_with_error
  has_many_attached :images
  has_many :section_bundles, dependent: :destroy

  validates :title, :slug, presence: true
  validates :slug, uniqueness: { scope: :store_id }
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :compare_at_price_cents, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :valid_schedule
  validate -> { validate_media(images) }

  scope :available_now, -> {
    where(active: true).where("starts_at IS NULL OR starts_at <= ?", Time.current)
      .where("ends_at IS NULL OR ends_at >= ?", Time.current)
  }

  def available_now?
    active? && (starts_at.blank? || starts_at <= Time.current) &&
      (ends_at.blank? || ends_at >= Time.current) && bundle_items.any?
  end

  def purchasable?(quantity = 1)
    available_now? && Inventory::Demand.new(quantities: bundle_items.index_with do |item|
      item.quantity * quantity
    end.transform_keys(&:product_variant)).available?
  end

  def savings_cents
    [compare_at_price_cents.to_i - price_cents, 0].max
  end

  private

  def valid_schedule
    errors.add(:ends_at, "must be after start") if starts_at && ends_at && ends_at <= starts_at
  end
end
