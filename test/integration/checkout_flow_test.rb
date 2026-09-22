require "test_helper"

class CheckoutFlowTest < ActionDispatch::IntegrationTest
  test "merchant-defined option values flow through cart and COD checkout" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    option = product.product_options.create!(name: "Volume")
    value = option.product_option_values.create!(value: "100ml")
    variant = product.product_variants.new(sku: "AMBER-100", price_cents: 250000, stock_quantity: 3)
    variant.product_variant_values.build(product_option_value: value)
    variant.save!

    host! "scentvault.example.com"
    get product_path("amber")
    assert_response :success
    assert_select "button[data-value-id='#{value.id}']", text: "100ml"

    post cart_items_path, params: { variant_id: variant.id, quantity: 2 }
    assert_redirected_to cart_path
    get cart_path
    assert_response :success
    assert_select "main", text: /100ml/

    get checkout_path
    assert_response :success
    assert_difference "Order.count", 1 do
      post checkout_path, params: { order: {
        customer_name: "Test Customer", customer_email: "customer@example.com",
        customer_phone: "9999999999", address_line_1: "123 Main Street",
        city: "Mumbai", state: "Maharashtra", postcode: "400001"
      } }
    end
    assert_redirected_to order_confirmation_path
    assert_equal 1, variant.reload.stock_quantity
    order = store.orders.last
    assert_equal 500000, order.total_cents
    assert_equal "100ml", order.order_items.first.option_summary
  end

  test "another store cannot add a variant to its cart" do
    first = Store.create!(name: "First", subdomain: "first")
    Store.create!(name: "Second", subdomain: "second")
    product = first.products.create!(title: "Amber", slug: "amber", status: "published")
    variant = product.product_variants.create!(sku: "AMBER", price_cents: 1000, stock_quantity: 2)

    host! "second.example.com"
    post cart_items_path, params: { variant_id: variant.id, quantity: 1 }
    assert_response :not_found
    assert_equal 0, CartItem.count
  end

  test "configured free shipping threshold controls COD shipping" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault",
      cod_shipping_fee_cents: 500, free_shipping_threshold_cents: 2000)
    assert_equal 500, store.shipping_fee_cents(subtotal_cents: 1999, postcode: "400001")
    assert_equal 0, store.shipping_fee_cents(subtotal_cents: 2000, postcode: "400001")
    host! "scentvault.example.com"
    get delivery_check_path, params: { postcode: "400001", subtotal_cents: 1999 }
    assert_equal 500, response.parsed_body.fetch("cod_shipping_fee_cents")
    get delivery_check_path, params: { postcode: "400001", subtotal_cents: 2000 }
    assert_equal 0, response.parsed_body.fetch("cod_shipping_fee_cents")
    store.update!(free_shipping_threshold_cents: 0)
    assert_equal 500, store.shipping_fee_cents(subtotal_cents: 2000, postcode: "400001")
    get delivery_check_path, params: { postcode: "400001", subtotal_cents: 2000 }
    assert_equal 500, response.parsed_body.fetch("cod_shipping_fee_cents")
  end
end
