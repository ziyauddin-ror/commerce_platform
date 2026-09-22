class DeliveryRule < ApplicationRecord
  belongs_to :store

  validates :pincode_pattern, presence: true, uniqueness: { scope: :store_id },
    format: { with: /\A(?:\d{6}|\d{1,5}\*)\z/ }
  validates :cod_shipping_fee_cents, :processing_days,
    numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  def matches?(postcode)
    return postcode.start_with?(pincode_pattern.delete_suffix("*")) if pincode_pattern.end_with?("*")

    postcode == pincode_pattern
  end
end
