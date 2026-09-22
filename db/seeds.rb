# Sample store data. Merchants replace it with verified catalog content in Store Admin.
store = Store.find_or_create_by!(subdomain: "scentvault") do |record|
  record.name = "Scent Vault Fragrances"
  record.currency = "INR"
end
store.update!(name: "Scent Vault Fragrances") if store.name == "Scent Vault"
theme_updates = {}
theme_updates[:primary_color] = "#0b1b32" if store.primary_color == "#101722"
theme_updates[:accent_color] = "#c8b991" if store.accent_color == "#d1b784"
theme_updates[:text_color] = "#f4f5f2" if store.text_color == "#f5f1e9"
store.update!(theme_updates) if theme_updates.any?
store.update!(announcement_text: "Considered fragrance, thoughtfully packed", tagline: "Considered fragrance, in your size.") if store.announcement_text.blank?
if !store.logo.attached? || %w[scentvault-temp-logo.png scentvault-logo-original.png].include?(store.logo.filename.to_s)
  store.logo.purge if store.logo.attached?
  store.logo.attach(io: File.open(Rails.root.join("app/assets/images/scentvault-logo.png")),
    filename: "scentvault-logo.png", content_type: "image/png")
  store.update!(show_name_with_logo: true)
end

about = store.static_pages.find_or_create_by!(slug: "about") do |page|
  page.title = "About Scent Vault"
  page.body = "Scent Vault Fragrances is a sample storefront. Product listings shown here are demonstration data until the verified catalog is added."
  page.active = true
end
contact = store.static_pages.find_or_create_by!(slug: "contact") do |page|
  page.title = "Contact"
  page.body = "Contact details can be configured in Store Admin."
  page.active = true
end

[
  ["Amber No. 01", "A sample amber-inspired fragrance listing.", [["5ml", 499], ["10ml", 899], ["20ml", 1599]]],
  ["Cedar & Iris", "A sample cedar-and-iris fragrance listing.", [["5ml", 549], ["10ml", 999], ["20ml", 1799]]],
  ["Midnight Oud", "A sample oud-inspired fragrance listing.", [["5ml", 649], ["10ml", 1199], ["20ml", 2199]]]
].each do |title, description, sizes|
  slug = title.parameterize
  product = store.products.find_or_create_by!(slug: slug) do |record|
    record.title = title
    record.description = description
    record.status = "published"
    record.demo = true
  end
  generated_demo = product.demo? || product.images.any? { |image| image.filename.to_s == "scentvault-demo-products.png" }
  next unless generated_demo

  product.update!(demo: true) unless product.demo?
  previous_copy = {
    "amber-no-01" => "A warm amber fragrance with a smooth, lingering finish.",
    "cedar-iris" => "Soft iris balanced by dry cedar and a clean musk base.",
    "midnight-oud" => "Rich woods, spice, and oud for evenings that stay with you."
  }
  product.update!(description: description) if product.description == previous_copy[slug]
  if product.images.empty?
    product.update!(image_size: "300% 100%", image_position: { "amber-no-01" => "left center", "cedar-iris" => "center", "midnight-oud" => "right center" }.fetch(slug))
    product.images.attach(io: File.open(Rails.root.join("app/assets/images/scentvault-demo-products.png")), filename: "scentvault-demo-products.png", content_type: "image/png")
  end
  option = product.product_options.find_or_create_by!(name: "Volume")
  source = product.inventory_source || product.create_inventory_source!(store: store,
    bottle_size_ml: 100, sealed_bottles: 2, open_ml: 0)
  if source.inventory_movements.empty? && source.total_ml.positive?
    source.inventory_movements.create!(store: store, unit: "ml", reason: "opening_stock",
      change_amount: source.total_ml, balance_after: source.total_ml)
  end
  sizes.each_with_index do |(size, price), index|
    value = option.product_option_values.find_or_create_by!(value: size) { |record| record.position = index }
    variant = product.product_variants.find_or_initialize_by(sku: "#{slug}-#{size}")
    if variant.new_record?
      variant.price_cents = price * 100
      variant.stock_quantity = 0
      variant.inventory_strategy = "volume"
      variant.volume_ml = size.to_i
      variant.product_variant_values.build(product_option_value: value)
      variant.save!
    elsif variant.inventory_strategy == "unit" && variant.stock_quantity == 25
      variant.update!(stock_quantity: 0, inventory_strategy: "volume", volume_ml: size.to_i)
    end
  end
end

hero = store.page_sections.find_or_create_by!(page_key: "home", module_type: "hero_banner", position: 0) do |section|
  section.title = "Scent Vault Fragrances"
  section.body = "Explore sample fragrance listings and discover the collection."
  section.cta_text = "Shop the collection"
  section.cta_url = "/shop"
end
unless hero.desktop_media.attached?
  hero.desktop_media.attach(io: File.open(Rails.root.join("app/assets/images/scentvault-demo-hero.png")), filename: "scentvault-demo-hero.png", content_type: "image/png")
end
if hero.body == "Discover a scent worth staying for. Explore refined fragrances in sizes made for discovery and everyday wear."
  hero.update!(title: "Scent Vault Fragrances", body: "Explore sample fragrance listings and discover the collection.", cta_text: "Shop the collection")
end

store.page_sections.find_or_create_by!(page_key: "home", module_type: "trust_strip", position: 1) do |section|
  section.body = "Sizes for discovery\nShop at your pace\nThoughtfully packed"
end
starter_trust = store.page_sections.find_by(page_key: "home", module_type: "trust_strip", position: 1)
if starter_trust&.body == "Fragrances for discovery\nSizes for every ritual\nThoughtfully packed"
  starter_trust.update!(body: "Sizes for discovery\nShop at your pace\nThoughtfully packed")
end
grid = store.page_sections.find_by(page_key: "home", module_type: "product_grid")
if grid.nil?
  store.page_sections.create!(page_key: "home", module_type: "product_grid", title: "Explore the collection",
    position: 2, item_count: 6, cta_text: "Shop all", cta_url: "/shop")
elsif grid.title == "Products"
  grid.update!(title: "Explore the collection", position: 2, item_count: 6, cta_text: "Shop all", cta_url: "/shop")
end

best_sellers = store.page_sections.find_or_create_by!(page_key: "home", module_type: "featured_product_rail", title: "Best Sellers") do |section|
  section.position = 3
  section.item_count = 3
  section.layout_style = "rail"
  section.body = "Sample picks from the demonstration catalog."
end
if best_sellers.section_products.empty?
  store.products.where(demo: true).order(:id).limit(3).each_with_index do |product, index|
    best_sellers.section_products.create!(product: product, position: index)
  end
end

demo_bundle = store.bundles.find_or_create_by!(slug: "demo-discovery-trio") do |bundle|
  bundle.title = "Demo Discovery Trio"
  bundle.description = "A sample combo pack using three demo listings."
  bundle.price_cents = 149_900
  bundle.active = true
  bundle.featured = true
end
if demo_bundle.bundle_items.empty?
  store.products.where(demo: true).order(:id).limit(3).each_with_index do |product, index|
    variant = product.product_variants.order(:price_cents).first
    demo_bundle.bundle_items.create!(product_variant: variant, quantity: 1, position: index) if variant
  end
end
store.page_sections.find_or_create_by!(page_key: "home", module_type: "bundle_rail", title: "Combo Packs") do |section|
  section.position = 4
  section.item_count = 4
  section.layout_style = "rail"
end
store.page_sections.find_or_create_by!(page_key: "home", module_type: "image_text", title: "About Us") do |section|
  section.position = 5
  section.body = "Scent Vault Fragrances is presented here with sample catalog data. Verified product details can be added and edited in Store Admin."
  section.cta_text = "Read more"
  section.cta_url = "/pages/about"
end
store.page_sections.find_or_create_by!(page_key: "home", module_type: "social_links", title: "Stay Connected") { |section| section.position = 6 }
store.page_sections.find_or_create_by!(page_key: "home", module_type: "newsletter", title: "Notes from Scent Vault") { |section| section.position = 7 }

[
  ["Home", "home", nil, nil], ["Shop", "shop", nil, nil], ["Combo Packs", "custom", nil, "/bundles"],
  ["About", "static_page", about.id, nil], ["Wishlist", "wishlist", nil, nil], ["Account", "account", nil, nil]
].each_with_index do |(label, link_type, target_id, custom_url), position|
  store.navigation_items.find_or_create_by!(location: "header", label: label) do |item|
    item.link_type = link_type
    item.target_id = target_id
    item.custom_url = custom_url
    item.position = position
  end
end
shop = store.navigation_items.find_by(location: "header", label: "Shop", link_type: "shop")
wishlist = store.navigation_items.find_by(location: "header", label: "Wishlist", link_type: "wishlist")
account = store.navigation_items.find_by(location: "header", label: "Account", link_type: "account")
home = store.navigation_items.find_by(location: "header", label: "Home", link_type: "home")
if shop&.position == 0 && wishlist&.position == 1 && account&.position == 2 && home&.position == 0
  { shop => 1, wishlist => 4, account => 5 }.each { |item, position| item.update!(position: position) }
end
[["About", "static_page", about.id], ["Contact", "static_page", contact.id], ["Shop", "shop", nil]].each_with_index do |(label, link_type, target_id), position|
  store.navigation_items.find_or_create_by!(location: "footer", label: label) do |item|
    item.link_type = link_type
    item.target_id = target_id
    item.position = position
  end
end
