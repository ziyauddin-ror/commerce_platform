require "test_helper"

class MerchantContentTest < ActionDispatch::IntegrationTest
  test "store menus resolve only their own catalog and allow nested links" do
    store = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    other = Store.create!(name: "Other", subdomain: "other")
    product = store.products.create!(title: "Amber", slug: "amber", status: "published")
    foreign_product = other.products.create!(title: "Foreign", slug: "foreign")
    parent = store.navigation_items.create!(label: "Discover", link_type: "shop")
    store.navigation_items.create!(label: "Amber", link_type: "product", target_id: product.id, parent: parent)
    invalid = store.navigation_items.new(label: "Foreign", link_type: "product", target_id: foreign_product.id)
    assert_not invalid.valid?

    host! "scentvault.example.com"
    get root_path
    assert_response :success
    assert_select "nav[aria-label='Main navigation'] a[href='/shop']", text: "Discover"
    assert_select "nav[aria-label='Main navigation'] a[href='/products/amber']", text: "Amber"
  end

  test "newsletter addresses stay within the current store" do
    first = Store.create!(name: "Scent Vault", subdomain: "scentvault")
    second = Store.create!(name: "Other", subdomain: "other")
    host! "scentvault.example.com"
    post newsletter_subscribers_path, params: { email: "Guest@Example.com" }
    assert_redirected_to root_path
    assert_equal "guest@example.com", first.newsletter_subscribers.sole.email
    assert_equal 0, second.newsletter_subscribers.count
  end

  test "storefront only renders safe section links" do
    store = Store.create!(name: "Store", subdomain: "safe-links")
    section = store.page_sections.create!(page_key: "home", module_type: "rich_text",
      title: "Discover", position: 1, cta_text: "Browse", cta_url: "/shop")
    host! "safe-links.example.com"

    get root_path
    assert_select "a[href='/shop']", text: "Browse"
    section.update_column(:cta_url, "javascript:alert(1)")
    get root_path
    assert_select "a", text: "Browse", count: 0
  end
end
