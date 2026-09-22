class InventorySource < ApplicationRecord
  belongs_to :store
  belongs_to :product
  has_many :inventory_movements, dependent: :restrict_with_error

  validates :bottle_size_ml, numericality: { only_integer: true, greater_than: 0 }
  validates :sealed_bottles, :open_ml, :partial_reserve_ml,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :partial_minimum_ml, numericality: { only_integer: true, greater_than: 0 }
  validates :partial_threshold_ml, :partial_price_per_ml_cents,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :partial_pricing_mode, inclusion: { in: %w[fixed proportional] }
  validates :partial_label, presence: true
  validate :valid_configuration

  def total_ml
    sealed_bottles * bottle_size_ml + open_ml
  end

  def available_quantity(variant)
    case variant.inventory_strategy
    when "volume" then total_ml / variant.volume_ml.to_i if variant.volume_ml.to_i.positive?
    when "full_bottle" then sealed_bottles
    when "partial_bottle" then partial_available? ? 1 : 0
    end.to_i
  end

  def partial_available?
    partial_enabled? && open_ml.positive? && partial_threshold_ml.present? &&
      open_ml <= partial_threshold_ml && open_ml >= partial_minimum_ml + partial_reserve_ml
  end

  def partial_price_cents(variant)
    return variant.price_cents unless partial_pricing_mode == "proportional"

    (open_ml - partial_reserve_ml) * partial_price_per_ml_cents.to_i
  end

  def fulfillable?(requirements)
    full_count = requirements.sum { |variant, quantity| variant.inventory_strategy == "full_bottle" ? quantity : 0 }
    partial_count = requirements.sum { |variant, quantity| variant.inventory_strategy == "partial_bottle" ? quantity : 0 }
    volume_needed = requirements.sum { |variant, quantity| variant.inventory_strategy == "volume" ? variant.volume_ml * quantity : 0 }
    return false if full_count > sealed_bottles || partial_count > 1
    return false if partial_count.positive? && !partial_available?

    remaining_open = partial_count.positive? ? 0 : open_ml
    volume_needed <= remaining_open + (sealed_bottles - full_count) * bottle_size_ml
  end

  def consume!(requirements, order:)
    raise ActiveRecord::RecordInvalid.new(self) unless fulfillable?(requirements)

    previous_total = total_ml
    full_count = requirements.sum { |variant, quantity| variant.inventory_strategy == "full_bottle" ? quantity : 0 }
    partial_count = requirements.sum { |variant, quantity| variant.inventory_strategy == "partial_bottle" ? quantity : 0 }
    volume_needed = requirements.sum { |variant, quantity| variant.inventory_strategy == "volume" ? variant.volume_ml * quantity : 0 }
    self.sealed_bottles -= full_count
    self.open_ml = 0 if partial_count.positive?
    if volume_needed > open_ml
      volume_needed -= open_ml
      self.open_ml = 0
      opened = (volume_needed.to_f / bottle_size_ml).ceil
      self.sealed_bottles -= opened
      self.open_ml = opened * bottle_size_ml - volume_needed
    else
      self.open_ml -= volume_needed
    end
    save!
    inventory_movements.create!(store: store, order: order, unit: "ml", reason: "sale",
      change_amount: total_ml - previous_total, balance_after: total_ml)
  end

  private

  def valid_configuration
    errors.add(:product, "must belong to the same store") if product && product.store_id != store_id
    errors.add(:open_ml, "cannot exceed bottle size") if bottle_size_ml && open_ml && open_ml > bottle_size_ml
    if persisted? && will_save_change_to_bottle_size_ml? && (sealed_bottles_in_database.to_i.positive? || open_ml_in_database.to_i.positive?)
      errors.add(:bottle_size_ml, "can only change when the source is empty")
    end
    if partial_enabled?
      errors.add(:partial_threshold_ml, "is required") if partial_threshold_ml.nil?
      if partial_threshold_ml && bottle_size_ml && partial_threshold_ml > bottle_size_ml
        errors.add(:partial_threshold_ml, "cannot exceed bottle size")
      end
    end
    if partial_pricing_mode == "proportional" && partial_price_per_ml_cents.to_i <= 0
      errors.add(:partial_price_per_ml_cents, "must be positive")
    end
  end
end
