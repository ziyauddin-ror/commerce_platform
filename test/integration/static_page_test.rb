require "test_helper"

class StaticPageTest < ActionDispatch::IntegrationTest
  test "published store page is reachable and draft page is not" do
    store = Store.create!(name: "Page Store", subdomain: "pages")
    page = store.static_pages.create!(title: "About", slug: "about", body: "Our story", active: true)
    host! "pages.example.com"

    get "/pages/about"
    assert_response :success
    assert_select "main", text: /Our story/

    page.update!(active: false)
    get "/pages/about"
    assert_response :not_found
  end

  test "draft page links do not appear in storefront navigation" do
    store = Store.create!(name: "Page Store", subdomain: "pages")
    page = store.static_pages.create!(title: "About", slug: "about", active: false)
    store.navigation_items.create!(label: "About", link_type: "static_page", target_id: page.id)
    host! "pages.example.com"

    get root_path
    assert_response :success
    assert_select "nav[aria-label='Main navigation'] a", text: "About", count: 0

    page.update!(active: true)
    get root_path
    assert_select "nav[aria-label='Main navigation'] a", text: "About", count: 1
  end
end
