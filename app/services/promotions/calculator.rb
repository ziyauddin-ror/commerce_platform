module Promotions
  class Calculator
    class Invalid < StandardError; end

    Result = Struct.new(:coupons, :discount_cents, keyword_init: true)

    def initialize(store:, codes:, subtotal_cents:, shipping_fee_cents:, email:, payment_mode:, order_items:, lock: false)
      @store = store
      @codes = Array(codes).flat_map { |value| value.to_s.split(/[\s,]+/) }.map(&:upcase).reject(&:blank?).uniq
      @subtotal_cents = subtotal_cents
      @shipping_fee_cents = shipping_fee_cents
      @email = email
      @payment_mode = payment_mode
      @order_items = order_items
      @lock = lock
    end

    def call
      coupons = if @codes.any?
        found = @store.coupons.where(code: @codes).includes(:coupon_targets).index_by(&:code)
        raise Invalid, "Coupon is unavailable." unless @codes.all? { |code| found.key?(code) }

        @codes.map { |code| found.fetch(code) }
      else
        @store.coupons.where(automatic: true, active: true).includes(:coupon_targets).order(:id).to_a
      end
      coupons.sort_by(&:id).each(&:lock!) if @lock
      coupons = coupons.select do |coupon|
        eligible = coupon.eligible?(subtotal_cents: @subtotal_cents, email: @email,
          payment_mode: @payment_mode, order_items: @order_items)
        raise Invalid, "Coupon is not valid for this order." if @codes.any? && !eligible

        eligible
      end
      if coupons.length > 1 && coupons.any? { |coupon| !coupon.stackable? }
        raise Invalid, "These coupons cannot be combined." if @codes.any?

        coupons = coupons.first(1)
      end
      discount = coupons.sum do |coupon|
        coupon.discount_cents(order_items: @order_items, shipping_fee_cents: @shipping_fee_cents)
      end
      Result.new(coupons: coupons, discount_cents: [discount, @subtotal_cents + @shipping_fee_cents].min)
    end
  end
end
