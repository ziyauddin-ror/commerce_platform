require "test_helper"

class CustomerAccountTest < ActionDispatch::IntegrationTest
  test "customer account, wishlist and orders stay inside one store" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    other_store = Store.create!(name: "Other", subdomain: "other")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    foreign_product = other_store.products.create!(title: "Foreign", slug: "foreign", status: "published")
    customer = store.customers.create!(name: "A Customer", email: "a@example.com", password: "password123")
    foreign_customer = other_store.customers.create!(name: "Other", email: "a@example.com", password: "password123")
    foreign_order = other_store.orders.create!(number: "OTHER123", customer: foreign_customer,
      customer_name: "Other", customer_email: "a@example.com", customer_phone: "9999999999",
      address_line_1: "123 Main", city: "Mumbai", state: "Maharashtra", postcode: "400001",
      subtotal_cents: 1000, shipping_fee_cents: 0, discount_cents: 0, total_cents: 1000)

    host! "scentvault.example.com"
    post customer_session_path, params: { email: customer.email, password: "password123" }
    assert_redirected_to account_path
    post wishlist_items_path, params: { product_id: product.id }
    assert_equal 1, customer.wishlist_items.count
    post wishlist_items_path, params: { product_id: foreign_product.id }
    assert_response :not_found
    get account_order_path(foreign_order)
    assert_response :not_found
  end

  test "guest wishlist merges once after sign in and cannot save another store product" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    other = Store.create!(name: "Other", subdomain: "other")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    foreign = other.products.create!(title: "Foreign", slug: "foreign", status: "published")
    customer = store.customers.create!(name: "A Customer", email: "a@example.com", password: "password123")

    host! "scentvault.example.com"
    post wishlist_items_path, params: { product_id: product.id }
    post wishlist_items_path, params: { product_id: product.id }
    assert_equal 0, customer.wishlist_items.count
    get wishlist_path
    assert_response :success
    assert_select ".product-card", count: 1
    post wishlist_items_path, params: { product_id: foreign.id }
    assert_response :not_found

    post customer_session_path, params: { email: customer.email, password: "password123" }
    assert_redirected_to account_path
    assert_equal [product.id], customer.wishlist_items.pluck(:product_id)
    get wishlist_path
    assert_select ".product-card", count: 1
  end
end
