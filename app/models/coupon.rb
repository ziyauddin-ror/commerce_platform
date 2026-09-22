class Coupon < ApplicationRecord
  TYPES = %w[fixed percentage free_shipping].freeze

  belongs_to :store
  has_many :coupon_targets, dependent: :destroy
  has_many :coupon_redemptions, dependent: :restrict_with_error

  before_validation :normalize_code
  validates :code, presence: true, uniqueness: { scope: :store_id }
  validates :discount_type, inclusion: { in: TYPES }
  validates :value, numericality: { greater_than_or_equal_to: 0 }
  validates :value, numericality: { less_than_or_equal_to: 100 }, if: -> { discount_type == "percentage" }
  validates :minimum_subtotal_cents, :maximum_discount_cents, :usage_limit, :per_customer_limit,
            numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validate :valid_configuration

  def eligible?(subtotal_cents:, email:, payment_mode:, order_items:)
    return false unless active? && (starts_at.blank? || starts_at <= Time.current) && (ends_at.blank? || ends_at >= Time.current)
    return false if minimum_subtotal_cents && subtotal_cents < minimum_subtotal_cents
    return false if cod_only? && payment_mode != "cod" || prepaid_only? && payment_mode != "prepaid"
    return false if usage_limit && coupon_redemptions.count >= usage_limit
    if email.present?
      normalized_email = email.downcase.strip
      return false if per_customer_limit && coupon_redemptions.where(customer_email: normalized_email).count >= per_customer_limit
      return false if first_order_only? && store.orders.where("lower(customer_email) = ?", normalized_email).exists?
    end
    scoped_items = eligible_items(order_items)
    scoped_items.any?
  end

  def discount_cents(order_items:, shipping_fee_cents:)
    eligible_subtotal = eligible_items(order_items).sum { |item| item[:price_cents] * item[:quantity] }
    amount = case discount_type
    when "fixed" then [value, eligible_subtotal].min
    when "percentage" then eligible_subtotal * value / 100
    when "free_shipping" then shipping_fee_cents
    end
    maximum_discount_cents ? [amount, maximum_discount_cents].min : amount
  end

  private

  def eligible_items(items)
    scopes = coupon_targets.to_a
    included = scopes.reject(&:excluded?)
    excluded = scopes.select(&:excluded?)
    items.select do |item|
      (included.empty? || included.any? { |scope| scope.matches?(item) }) &&
        excluded.none? { |scope| scope.matches?(item) }
    end
  end

  def normalize_code
    self.code = code.to_s.strip.upcase
  end

  def valid_configuration
    errors.add(:ends_at, "must be after start") if starts_at && ends_at && ends_at <= starts_at
    errors.add(:base, "Choose one payment restriction") if cod_only? && prepaid_only?
    errors.add(:value, "must be positive") if discount_type != "free_shipping" && value.to_i <= 0
  end
end
