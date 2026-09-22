class ProductVariant < ApplicationRecord
  include ValidatedMedia
  INVENTORY_STRATEGIES = %w[unit volume full_bottle partial_bottle].freeze
  belongs_to :product
  has_many :product_variant_values, dependent: :destroy
  has_many :product_option_values, through: :product_variant_values
  has_many :cart_items, dependent: :restrict_with_error
  has_many :order_items, dependent: :restrict_with_error
  has_many :bundle_items, dependent: :restrict_with_error
  has_one_attached :image

  before_validation :set_option_signature

  validates :sku, presence: true, uniqueness: { scope: :product_id }
  validates :price_cents, numericality: { greater_than_or_equal_to: 0 }
  validates :stock_quantity, numericality: { greater_than_or_equal_to: 0 }
  validates :inventory_strategy, inclusion: { in: INVENTORY_STRATEGIES }
  validates :compare_at_price_cents, :weight_grams, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :option_values_form_a_unique_combination
  validate :valid_inventory_strategy
  validate -> { validate_media(image) }

  def purchasable?
    active? && available_quantity.positive? && product.status == "published" &&
      product_option_values.length == product.product_options.length &&
      product_option_values.all?(&:active?)
  end

  def available_quantity
    return stock_quantity if inventory_strategy == "unit"

    product.inventory_source&.available_quantity(self).to_i
  end

  def current_price_cents
    return product.inventory_source.partial_price_cents(self) if inventory_strategy == "partial_bottle" && product.inventory_source

    price_cents
  end

  private

  def valid_inventory_strategy
    if inventory_strategy == "volume"
      errors.add(:volume_ml, "must be positive") unless volume_ml.to_i.positive?
    elsif volume_ml.present?
      errors.add(:volume_ml, "is only used for volume inventory")
    end
    return if inventory_strategy == "unit"

    errors.add(:base, "Configure a product inventory source first") unless product&.inventory_source
    errors.add(:stock_quantity, "must be zero for shared inventory") unless stock_quantity.to_i.zero?
  end

  def option_values_form_a_unique_combination
    values = product_variant_values.to_a.map(&:product_option_value)
    option_count = product&.product_options&.size.to_i
    if option_count.positive? && values.length != option_count
      errors.add(:base, "Choose one value for each product option")
    end
    return if values.empty?

    option_ids = values.map { |value| value.product_option.product_id == product_id ? value.product_option_id : nil }
    errors.add(:base, "Option values must belong to this product") if option_ids.include?(nil)
    errors.add(:base, "Choose only one value per option") if option_ids.compact.uniq.length != option_ids.compact.length
    sibling_variants = product.product_variants.where.not(id: id).includes(:product_option_values)
    if sibling_variants.any? { |variant| variant.product_option_value_ids.sort == values.map(&:id).sort }
      errors.add(:base, "Another variant already uses this option combination")
    end
  end

  def set_option_signature
    ids = product_variant_values.map(&:product_option_value_id).compact.sort
    self.option_signature = ids.any? ? ids.join("-") : nil
  end
end
