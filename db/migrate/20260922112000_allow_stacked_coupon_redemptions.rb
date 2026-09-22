class AllowStackedCouponRedemptions < ActiveRecord::Migration[8.1]
  def change
    remove_index :coupon_redemptions, :order_id
    add_index :coupon_redemptions, [:order_id, :coupon_id], unique: true
  end
end
