require "test_helper"

class StorefrontTest < ActionDispatch::IntegrationTest
  test "a store only shows its own products" do
    scent_vault = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    another_store = Store.create!(name: "Another Store", subdomain: "another")
    scent_vault.products.create!(title: "Amber", slug: "amber", status: "published")
    another_store.products.create!(title: "Hidden", slug: "hidden", status: "published")

    host! "scentvault.example.com"
    get root_path
    assert_response :success
    assert_select "h3", text: "Amber"
    assert_select "h3", text: "Hidden", count: 0

    get product_path("hidden")
    assert_response :not_found
  end
end
