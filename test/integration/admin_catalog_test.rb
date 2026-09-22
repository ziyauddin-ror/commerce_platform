require "test_helper"

class AdminCatalogTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "admin writes stay inside its store and a new option value can become purchasable" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    other = Store.create!(name: "Other", subdomain: "other")
    admin = AdminUser.create!(store: store, email: "owner@example.com", password: "password123")
    foreign_product = other.products.create!(title: "Foreign", slug: "foreign")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    option = product.product_options.create!(name: "Volume")

    host! "scentvault.example.com"
    sign_in admin
    get admin_product_path(foreign_product)
    assert_response :not_found
    sign_in admin

    post admin_product_option_values_path(product, option), params: {
      product_option_value: { value: "100ml", position: 1, active: true }
    }
    assert_redirected_to admin_product_path(product)
    value = option.product_option_values.find_by!(value: "100ml")
    variant = product.product_variants.find_by!(option_signature: value.id.to_s)
    assert_not variant.active?

    patch admin_product_variant_path(product, variant), params: {
      product_variant: { sku: "AMBER-100", price_cents: 250000,
        stock_quantity: 3, active: true, option_value_ids: [value.id] }
    }
    assert_redirected_to admin_product_path(product)
    get product_path(product.slug)
    assert_response :success
    assert_select "button[data-value-id='#{value.id}']", text: "100ml"
  end

  test "admin works in its own store regardless of storefront host" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    other = Store.create!(name: "Other", subdomain: "other")
    admin = AdminUser.create!(store: other, email: "other@example.com", password: "password123")
    foreign_product = store.products.create!(title: "Private", slug: "private")

    host! "scentvault.example.com"
    sign_in admin
    get admin_root_path
    assert_response :success
    assert_select ".admin-store-context", text: /Other/
    get admin_product_path(foreign_product)
    assert_response :not_found
  end
end
