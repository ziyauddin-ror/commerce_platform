require "test_helper"

class AdminSmokeTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  test "merchant can reach sign in and password reset forms" do
    Store.create!(name: "Admin Store", subdomain: "admin-store")
    host! "admin-store.example.com"

    get new_admin_user_session_path
    assert_response :success
    assert_select "form[action='#{admin_user_session_path}']"
    assert_select "header.platform-auth-header", text: /Commerce Platform/
    assert_select "nav[aria-label='Main navigation']", count: 0
    get new_admin_user_password_path
    assert_response :success
    assert_select "form[action='#{admin_user_password_path}']"
  end

  test "merchant signs in to its own admin" do
    store = Store.create!(name: "Admin Store", subdomain: "admin-store")
    AdminUser.create!(store: store, email: "admin@example.com", password: "password123")
    host! "admin-store.example.com"

    post admin_user_session_path, params: { admin_user: { email: "admin@example.com", password: "password123" } }
    assert_redirected_to admin_root_path
    follow_redirect!
    assert_response :success
    assert_select "header.admin-header", text: /Admin Store/
  end

  test "admin access is independent of storefront host and remains store scoped" do
    first = Store.create!(name: "First Store", subdomain: "first")
    second = Store.create!(name: "Second Store", subdomain: "second")
    admin = AdminUser.create!(store: first, email: "first@example.com", password: "password123")
    foreign_product = second.products.create!(title: "Other Product", slug: "other")
    host! "localhost"

    get new_admin_user_session_path
    assert_response :success
    sign_in admin
    get admin_root_path
    assert_response :success
    assert_select ".admin-store-context", text: /First Store/
    get admin_product_path(foreign_product)
    assert_response :not_found
  end

  test "store admin sections render for a signed-in merchant" do
    store = Store.create!(name: "Admin Store", subdomain: "admin-store")
    admin = AdminUser.create!(store: store, email: "admin@example.com", password: "password123")
    host! "admin-store.example.com"
    sign_in admin

    %w[admin_root admin_products admin_collections admin_bundles admin_page_sections
      admin_static_pages admin_navigation_items admin_coupons admin_delivery_rules
      admin_orders admin_customers admin_reviews admin_newsletter_subscribers
      admin_settings].each do |route_name|
      get public_send("#{route_name}_path")
      assert_response :success, "#{route_name} failed"
      assert_select "header.admin-header", text: /Admin Store/
      assert_select "header.admin-header", text: /Commerce Platform/
    end
  end

  test "store theme settings persist and reach the storefront" do
    store = Store.create!(name: "Admin Store", subdomain: "admin-store")
    admin = AdminUser.create!(store: store, email: "admin@example.com", password: "password123")
    host! "admin-store.example.com"
    sign_in admin

    patch admin_settings_path, params: { store: {
      primary_color: "#0b1b32", accent_color: "#c8b991", text_color: "#f4f5f2"
    } }
    assert_redirected_to admin_settings_path
    assert_equal "#0b1b32", store.reload.primary_color

    get root_path
    assert_response :success
    assert_select "body[style*='#0b1b32'][style*='#c8b991']"
  end

  test "merchant creates and hides a page section and updates contact links" do
    store = Store.create!(name: "Admin Store", subdomain: "admin-store")
    admin = AdminUser.create!(store: store, email: "admin@example.com", password: "password123")
    host! "admin-store.example.com"
    sign_in admin

    post admin_page_sections_path, params: { page_section: {
      page_key: "home", module_type: "rich_text", region: "after", position: 2,
      enabled: true, title: "Our story", body: "Merchant-written content",
      cta_text: "Browse", cta_url: "/shop", item_count: 0,
      layout_style: "grid", spacing: "standard", mobile_behavior: "show"
    } }
    assert_redirected_to admin_page_sections_path(page_key: "home")
    section = store.page_sections.find_by!(title: "Our story")

    patch admin_settings_path, params: { store: {
      whatsapp_enabled: true, whatsapp_number: "919999999999",
      whatsapp_message: "Hello", social_instagram: "https://instagram.com/example"
    } }
    assert_redirected_to admin_settings_path
    get root_path
    assert_select "h2", text: "Our story"
    assert_select "a.whatsapp-float[href^='https://wa.me/919999999999']"
    assert_select "footer a[href='https://instagram.com/example']", text: "Instagram"

    patch admin_page_section_path(section), params: { page_section: {
      page_key: "home", module_type: "rich_text", region: "after", position: 2,
      enabled: false, title: "Our story", item_count: 0,
      layout_style: "grid", spacing: "standard", mobile_behavior: "show"
    } }
    assert_redirected_to admin_page_sections_path(page_key: "home")
    get root_path
    assert_select "h2", text: "Our story", count: 0
  end
end
