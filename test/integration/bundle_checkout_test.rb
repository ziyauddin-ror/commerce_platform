require "test_helper"

class BundleCheckoutTest < ActionDispatch::IntegrationTest
  test "bundle and individual item share stock at checkout" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    variant = product.product_variants.create!(sku: "AMBER", price_cents: 1000, stock_quantity: 3)
    bundle = store.bundles.create!(title: "Discovery pair", slug: "discovery-pair",
                                    price_cents: 1500, active: true)
    bundle.bundle_items.create!(product_variant: variant, quantity: 2)

    host! "scentvault.example.com"
    get bundle_path(bundle.slug)
    assert_response :success
    post cart_items_path, params: { bundle_id: bundle.id, quantity: 1 }
    assert_redirected_to cart_path
    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    assert_redirected_to cart_path

    assert_difference "Order.count", 1 do
      post checkout_path, params: { order: order_details }
    end
    assert_redirected_to order_confirmation_path
    assert_equal 0, variant.reload.stock_quantity
    order = store.orders.last
    assert_equal 2, order.order_items.count
    assert_equal 2500 + store.cod_shipping_fee_cents, order.total_cents
  end

  private

  def order_details
    { customer_name: "Test Customer", customer_email: "customer@example.com",
      customer_phone: "9999999999", address_line_1: "123 Main Street",
      city: "Mumbai", state: "Maharashtra", postcode: "400001" }
  end
end
