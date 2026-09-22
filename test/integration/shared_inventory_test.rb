require "test_helper"

class SharedInventoryTest < ActionDispatch::IntegrationTest
  test "volume variants draw from one source and cannot oversell through bundles" do
    store = Store.create!(name: "Test Store", subdomain: "shared")
    product = store.products.create!(title: "Sample", slug: "sample", status: "published")
    source = product.create_inventory_source!(store: store, bottle_size_ml: 100,
      sealed_bottles: 1, open_ml: 0)
    option = product.product_options.create!(name: "Volume")
    small = variant_for(product, option, "20ml", 20)
    large = variant_for(product, option, "50ml", 50)
    bundle = store.bundles.create!(title: "Pair", slug: "pair", price_cents: 1500, active: true)
    bundle.bundle_items.create!(product_variant: large, quantity: 1)

    assert_equal 5, small.available_quantity
    assert_equal 2, large.available_quantity
    assert bundle.purchasable?

    host! "shared.example.com"
    post cart_items_path, params: { variant_id: small.id, quantity: 3 }
    post cart_items_path, params: { bundle_id: bundle.id, quantity: 1 }
    post checkout_path, params: { order: address }
    assert_redirected_to cart_path
    assert_equal 100, source.reload.total_ml
    assert_equal 0, store.orders.count

    delete cart_item_path(CartItem.find_by!(bundle: bundle))
    post checkout_path, params: { order: address }
    assert_redirected_to order_confirmation_path
    assert_equal 40, source.reload.total_ml
    assert_equal 2, small.available_quantity
    assert_equal 0, large.available_quantity
    assert_equal(-60, source.inventory_movements.where(reason: "sale").sum(:change_amount))
  end

  test "full and partial bottles use the same source without double counting" do
    store = Store.create!(name: "Test Store", subdomain: "shared")
    product = store.products.create!(title: "Sample", slug: "sample", status: "published")
    source = product.create_inventory_source!(store: store, bottle_size_ml: 100,
      sealed_bottles: 1, open_ml: 25, partial_enabled: true,
      partial_threshold_ml: 30, partial_minimum_ml: 10, partial_reserve_ml: 5,
      partial_pricing_mode: "proportional", partial_price_per_ml_cents: 10)
    full = product.product_variants.create!(sku: "FULL", price_cents: 1000,
      stock_quantity: 0, inventory_strategy: "full_bottle")
    partial = product.product_variants.create!(sku: "PART", price_cents: 0,
      stock_quantity: 0, inventory_strategy: "partial_bottle")

    assert_equal 1, full.available_quantity
    assert_equal 1, partial.available_quantity
    assert_equal 200, partial.current_price_cents
    assert Inventory::Demand.new(quantities: { full => 1, partial => 1 }).available?
    assert_not Inventory::Demand.new(quantities: { full => 2 }).available?
    assert_not Inventory::Demand.new(quantities: { partial => 2 }).available?
    source.update!(partial_enabled: false)
    assert_equal 0, partial.available_quantity
  end

  private

  def variant_for(product, option, label, volume)
    value = option.product_option_values.create!(value: label)
    variant = product.product_variants.new(sku: label, price_cents: 1000,
      stock_quantity: 0, inventory_strategy: "volume", volume_ml: volume)
    variant.product_variant_values.build(product_option_value: value)
    variant.save!
    variant
  end

  def address
    { customer_name: "Test Customer", customer_email: "shared@example.com",
      customer_phone: "9999999999", address_line_1: "123 Main Street",
      city: "Mumbai", state: "Maharashtra", postcode: "400001" }
  end
end
