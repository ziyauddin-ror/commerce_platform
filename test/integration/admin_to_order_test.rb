require "test_helper"

class AdminToOrderTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "merchant catalog changes reach checkout and return to order admin" do
    store = Store.create!(name: "Store", subdomain: "flow")
    admin = AdminUser.create!(store: store, email: "owner@example.com", password: "password123")
    host! "flow.example.com"
    sign_in admin

    post admin_products_path, params: { product: {
      title: "Discovery Fragrance", slug: "discovery-fragrance", description: "Sample listing",
      status: "published", collection_ids: []
    } }
    product = store.products.find_by!(slug: "discovery-fragrance")
    assert_redirected_to admin_product_path(product)

    post admin_product_options_path(product), params: { product_option: { name: "Volume", position: 0 } }
    option = product.product_options.find_by!(name: "Volume")
    post admin_product_option_values_path(product, option), params: {
      product_option_value: { value: "15ml", position: 0, active: true }
    }
    value = option.product_option_values.find_by!(value: "15ml")
    variant = product.product_variants.find_by!(option_signature: value.id.to_s)
    patch admin_product_variant_path(product, variant), params: { product_variant: {
      sku: "DISCOVERY-15", price_cents: 15900, stock_quantity: 2,
      active: true, option_value_ids: [value.id]
    } }
    assert_redirected_to admin_product_path(product)

    get product_path(product.slug)
    assert_response :success
    assert_select "button[data-value-id='#{value.id}']", text: "15ml"
    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    assert_redirected_to cart_path
    post checkout_path, params: { order: {
      customer_name: "Customer", customer_email: "customer@example.com",
      customer_phone: "9999999999", address_line_1: "123 Main Street",
      city: "Mumbai", state: "Maharashtra", postcode: "400001"
    } }
    assert_redirected_to order_confirmation_path
    assert_equal 1, variant.reload.stock_quantity

    order = store.orders.sole
    get admin_order_path(order)
    assert_response :success
    assert_select "main", text: /DISCOVERY-15|15ml/
    patch admin_order_path(order), params: { order: { status: "packed" } }
    assert_redirected_to admin_order_path(order)
    assert_equal "packed", order.reload.status
  end
end
