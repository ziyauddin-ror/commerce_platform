class Order < ApplicationRecord
  STATUSES = %w[placed packed shipped out_for_delivery delivered cancelled returned].freeze

  belongs_to :store
  has_many :order_items, dependent: :restrict_with_error
  has_many :coupon_redemptions, dependent: :restrict_with_error
  has_many :applied_coupons, through: :coupon_redemptions, source: :coupon
  belongs_to :coupon, optional: true
  belongs_to :customer, optional: true

  before_validation :assign_number, on: :create

  validates :number, :customer_name, :customer_email, :customer_phone,
            :address_line_1, :city, :state, :postcode, presence: true
  validates :number, uniqueness: { scope: :store_id }
  validates :customer_email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :status, inclusion: { in: STATUSES }
  validates :payment_mode, inclusion: { in: %w[cod] }
  validates :subtotal_cents, :shipping_fee_cents, :discount_cents, :total_cents,
            numericality: { greater_than_or_equal_to: 0 }
  validate :customer_belongs_to_store
  validate :consistent_total
  validate :valid_status_transition, if: -> { persisted? && will_save_change_to_status? }

  private

  def customer_belongs_to_store
    return if customer.nil? || customer.store_id == store_id

    errors.add(:customer, "must belong to the order's store")
  end

  def consistent_total
    return if [subtotal_cents, shipping_fee_cents, discount_cents, total_cents].any?(&:nil?)
    return if total_cents == subtotal_cents + shipping_fee_cents - discount_cents

    errors.add(:total_cents, "must match subtotal, shipping and discount")
  end

  def valid_status_transition
    allowed = {
      "placed" => %w[packed cancelled],
      "packed" => %w[shipped cancelled],
      "shipped" => %w[out_for_delivery returned],
      "out_for_delivery" => %w[delivered returned],
      "delivered" => %w[returned],
      "cancelled" => [], "returned" => []
    }
    previous_status = status_in_database
    errors.add(:status, "cannot move from #{previous_status} to #{status}") unless allowed.fetch(previous_status, []).include?(status)
  end

  def assign_number
    self.number ||= SecureRandom.alphanumeric(10).upcase
  end
end
