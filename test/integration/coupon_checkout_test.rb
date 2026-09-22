require "test_helper"

class CouponCheckoutTest < ActionDispatch::IntegrationTest
  test "direct coupon has no minimum and usage limit is enforced" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault", cod_shipping_fee_cents: 500)
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    variant = product.product_variants.create!(sku: "AMBER", price_cents: 1000, stock_quantity: 3)
    coupon = store.coupons.create!(code: "welcome", discount_type: "fixed", value: 300, usage_limit: 1)

    host! "scentvault.example.com"
    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    post checkout_coupon_path, params: { coupon_code: "welcome" }
    post checkout_path, params: { order: order_details }
    assert_redirected_to order_confirmation_path
    assert_equal 1200, store.orders.last.total_cents
    assert_equal 1, coupon.coupon_redemptions.count

    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    post checkout_coupon_path, params: { coupon_code: "welcome" }
    assert_no_difference "Order.count" do
      post checkout_path, params: { order: order_details }
    end
    assert_redirected_to checkout_path
  end

  test "conditional coupon only applies above its minimum" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    coupon = store.coupons.create!(code: "above", discount_type: "percentage", value: 10,
                                    minimum_subtotal_cents: 2000)
    item = [{ product_id: 1, price_cents: 1000, quantity: 1 }]
    assert_not coupon.eligible?(subtotal_cents: 1000, email: "a@example.com",
      payment_mode: "cod", order_items: item)
    assert coupon.eligible?(subtotal_cents: 2000, email: "a@example.com",
      payment_mode: "cod", order_items: item)
  end

  test "coupon targets match variants collections and tags without crossing stores" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    other_store = Store.create!(name: "Other", subdomain: "other")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published", tags: ["warm"])
    variant = product.product_variants.create!(sku: "AMBER", price_cents: 1000, stock_quantity: 2)
    collection = store.collections.create!(title: "Evening", slug: "evening")
    product.collection_products.create!(collection: collection)
    coupon = store.coupons.create!(code: "targeted", discount_type: "fixed", value: 200)
    item = { product_id: product.id, variant_id: variant.id, collection_ids: [collection.id], tags: product.tags,
             price_cents: 1000, quantity: 1 }

    [:product, :product_variant, :collection, :tag].each do |kind|
      coupon.coupon_targets.delete_all
      coupon.coupon_targets.create!("#{kind}_id" => { product: product.id,
        product_variant: variant.id, collection: collection.id }.fetch(kind)) unless kind == :tag
      coupon.coupon_targets.create!(tag: "warm") if kind == :tag
      assert coupon.eligible?(subtotal_cents: 1000, email: "a@example.com", payment_mode: "cod", order_items: [item])
      assert_equal 200, coupon.discount_cents(order_items: [item], shipping_fee_cents: 0)
    end

    foreign_product = other_store.products.create!(title: "Foreign", slug: "foreign")
    assert_raises(ActiveRecord::RecordInvalid) { coupon.coupon_targets.create!(product: foreign_product) }
    coupon.coupon_targets.delete_all
    coupon.coupon_targets.create!(tag: "cool", excluded: true)
    assert coupon.eligible?(subtotal_cents: 1000, email: "a@example.com", payment_mode: "cod", order_items: [item])
    coupon.coupon_targets.create!(tag: "warm", excluded: true)
    assert_not coupon.eligible?(subtotal_cents: 1000, email: "a@example.com", payment_mode: "cod", order_items: [item])
  end

  test "stackable coupons combine and non-stackable coupons cannot be combined" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault", cod_shipping_fee_cents: 500)
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    variant = product.product_variants.create!(sku: "AMBER", price_cents: 1000, stock_quantity: 3)
    first = store.coupons.create!(code: "SAVE", discount_type: "fixed", value: 200, stackable: true)
    second = store.coupons.create!(code: "SHIP", discount_type: "free_shipping", value: 0, stackable: true)

    host! "scentvault.example.com"
    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    post checkout_coupon_path, params: { coupon_code: "SAVE, SHIP" }
    post checkout_path, params: { order: order_details }
    assert_redirected_to order_confirmation_path
    order = store.orders.last
    assert_equal 800, order.total_cents
    assert_equal [first.id, second.id].sort, order.applied_coupons.pluck(:id).sort

    first.update!(stackable: false)
    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    post checkout_coupon_path, params: { coupon_code: "SAVE, SHIP" }
    assert_no_difference "Order.count" do
      post checkout_path, params: { order: order_details }
    end
    assert_redirected_to checkout_path
  end

  private

  def order_details
    { customer_name: "Test Customer", customer_email: "customer@example.com",
      customer_phone: "9999999999", address_line_1: "123 Main Street",
      city: "Mumbai", state: "Maharashtra", postcode: "400001" }
  end
end
