class CouponRedemption < ApplicationRecord
  belongs_to :coupon
  belongs_to :order
  validates :coupon_id, uniqueness: { scope: :order_id }
end
