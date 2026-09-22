# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_09_22_115500) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_admin_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
    t.index ["store_id"], name: "index_admin_users_on_store_id"
  end

  create_table "bundle_items", force: :cascade do |t|
    t.bigint "bundle_id", null: false
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "product_variant_id", null: false
    t.integer "quantity", default: 1, null: false
    t.datetime "updated_at", null: false
    t.index ["bundle_id", "product_variant_id"], name: "index_bundle_items_on_bundle_id_and_product_variant_id", unique: true
    t.index ["bundle_id"], name: "index_bundle_items_on_bundle_id"
    t.index ["product_variant_id"], name: "index_bundle_items_on_product_variant_id"
  end

  create_table "bundles", force: :cascade do |t|
    t.boolean "active", default: false, null: false
    t.integer "compare_at_price_cents"
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "ends_at"
    t.boolean "featured", default: false, null: false
    t.integer "position", default: 0, null: false
    t.integer "price_cents", null: false
    t.string "slug", null: false
    t.datetime "starts_at"
    t.bigint "store_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "slug"], name: "index_bundles_on_store_id_and_slug", unique: true
    t.index ["store_id"], name: "index_bundles_on_store_id"
  end

  create_table "cart_items", force: :cascade do |t|
    t.bigint "bundle_id"
    t.bigint "cart_id", null: false
    t.datetime "created_at", null: false
    t.bigint "product_variant_id"
    t.integer "quantity", default: 1, null: false
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["bundle_id"], name: "index_cart_items_on_bundle_id"
    t.index ["cart_id", "bundle_id"], name: "index_cart_items_on_cart_id_and_bundle_id", unique: true, where: "(bundle_id IS NOT NULL)"
    t.index ["cart_id", "product_variant_id"], name: "index_cart_items_on_cart_id_and_product_variant_id", unique: true
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["product_variant_id"], name: "index_cart_items_on_product_variant_id"
    t.index ["store_id"], name: "index_cart_items_on_store_id"
    t.check_constraint "(product_variant_id IS NOT NULL) <> (bundle_id IS NOT NULL)", name: "cart_item_single_merchandise"
  end

  create_table "carts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id"], name: "index_carts_on_store_id"
  end

  create_table "collection_products", force: :cascade do |t|
    t.bigint "collection_id", null: false
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["collection_id", "product_id"], name: "index_collection_products_on_collection_id_and_product_id", unique: true
    t.index ["collection_id"], name: "index_collection_products_on_collection_id"
    t.index ["product_id"], name: "index_collection_products_on_product_id"
  end

  create_table "collections", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "position", default: 0, null: false
    t.string "slug", null: false
    t.bigint "store_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "slug"], name: "index_collections_on_store_id_and_slug", unique: true
    t.index ["store_id"], name: "index_collections_on_store_id"
  end

  create_table "coupon_redemptions", force: :cascade do |t|
    t.bigint "coupon_id", null: false
    t.datetime "created_at", null: false
    t.string "customer_email", null: false
    t.bigint "order_id", null: false
    t.datetime "updated_at", null: false
    t.index ["coupon_id", "customer_email"], name: "index_coupon_redemptions_on_coupon_id_and_customer_email"
    t.index ["coupon_id"], name: "index_coupon_redemptions_on_coupon_id"
    t.index ["order_id", "coupon_id"], name: "index_coupon_redemptions_on_order_id_and_coupon_id", unique: true
  end

  create_table "coupon_targets", force: :cascade do |t|
    t.bigint "collection_id"
    t.bigint "coupon_id", null: false
    t.datetime "created_at", null: false
    t.boolean "excluded", default: false, null: false
    t.bigint "product_id"
    t.bigint "product_variant_id"
    t.string "tag"
    t.datetime "updated_at", null: false
    t.index ["collection_id"], name: "index_coupon_targets_on_collection_id"
    t.index ["coupon_id", "collection_id"], name: "index_coupon_targets_on_collection", unique: true, where: "(collection_id IS NOT NULL)"
    t.index ["coupon_id", "product_id"], name: "index_coupon_targets_on_coupon_id_and_product_id", unique: true
    t.index ["coupon_id", "product_variant_id"], name: "index_coupon_targets_on_variant", unique: true, where: "(product_variant_id IS NOT NULL)"
    t.index ["coupon_id", "tag"], name: "index_coupon_targets_on_tag", unique: true, where: "(tag IS NOT NULL)"
    t.index ["coupon_id"], name: "index_coupon_targets_on_coupon_id"
    t.index ["product_id"], name: "index_coupon_targets_on_product_id"
    t.index ["product_variant_id"], name: "index_coupon_targets_on_product_variant_id"
    t.check_constraint "(\nCASE\n    WHEN product_id IS NOT NULL THEN 1\n    ELSE 0\nEND +\nCASE\n    WHEN product_variant_id IS NOT NULL THEN 1\n    ELSE 0\nEND +\nCASE\n    WHEN collection_id IS NOT NULL THEN 1\n    ELSE 0\nEND +\nCASE\n    WHEN tag IS NOT NULL THEN 1\n    ELSE 0\nEND) = 1", name: "coupon_target_single_scope"
  end

  create_table "coupons", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.boolean "automatic", default: false, null: false
    t.boolean "cod_only", default: false, null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.string "discount_type", null: false
    t.datetime "ends_at"
    t.boolean "first_order_only", default: false, null: false
    t.integer "maximum_discount_cents"
    t.integer "minimum_subtotal_cents"
    t.integer "per_customer_limit"
    t.boolean "prepaid_only", default: false, null: false
    t.boolean "stackable", default: false, null: false
    t.datetime "starts_at"
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.integer "usage_limit"
    t.integer "value", default: 0, null: false
    t.index ["store_id", "code"], name: "index_coupons_on_store_id_and_code", unique: true
    t.index ["store_id"], name: "index_coupons_on_store_id"
  end

  create_table "customer_addresses", force: :cascade do |t|
    t.string "address_line_1", null: false
    t.string "address_line_2"
    t.string "city", null: false
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.boolean "default_address", default: false, null: false
    t.string "label", default: "Home", null: false
    t.string "postcode", null: false
    t.string "state", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_customer_addresses_on_customer_id"
  end

  create_table "customers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.string "phone"
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "email"], name: "index_customers_on_store_id_and_email", unique: true
    t.index ["store_id"], name: "index_customers_on_store_id"
  end

  create_table "delivery_rules", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.boolean "cod_available", default: true, null: false
    t.integer "cod_shipping_fee_cents"
    t.datetime "created_at", null: false
    t.string "pincode_pattern", null: false
    t.integer "position", default: 0, null: false
    t.integer "processing_days"
    t.boolean "serviceable", default: true, null: false
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "pincode_pattern"], name: "index_delivery_rules_on_store_id_and_pincode_pattern", unique: true
    t.index ["store_id"], name: "index_delivery_rules_on_store_id"
  end

  create_table "inventory_movements", force: :cascade do |t|
    t.bigint "admin_user_id"
    t.integer "balance_after", null: false
    t.integer "change_amount", null: false
    t.datetime "created_at", null: false
    t.bigint "inventory_source_id"
    t.text "note"
    t.bigint "order_id"
    t.bigint "product_variant_id"
    t.string "reason", null: false
    t.bigint "store_id", null: false
    t.string "unit", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_inventory_movements_on_admin_user_id"
    t.index ["inventory_source_id"], name: "index_inventory_movements_on_inventory_source_id"
    t.index ["order_id"], name: "index_inventory_movements_on_order_id"
    t.index ["product_variant_id"], name: "index_inventory_movements_on_product_variant_id"
    t.index ["store_id", "created_at"], name: "index_inventory_movements_on_store_id_and_created_at"
    t.index ["store_id"], name: "index_inventory_movements_on_store_id"
  end

  create_table "inventory_sources", force: :cascade do |t|
    t.integer "bottle_size_ml", null: false
    t.datetime "created_at", null: false
    t.integer "lock_version", default: 0, null: false
    t.integer "open_ml", default: 0, null: false
    t.boolean "partial_auto_show", default: true, null: false
    t.boolean "partial_enabled", default: false, null: false
    t.string "partial_label", default: "Partial Bottle", null: false
    t.integer "partial_minimum_ml", default: 1, null: false
    t.integer "partial_price_per_ml_cents"
    t.string "partial_pricing_mode", default: "fixed", null: false
    t.integer "partial_reserve_ml", default: 0, null: false
    t.integer "partial_threshold_ml"
    t.bigint "product_id", null: false
    t.integer "sealed_bottles", default: 0, null: false
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id"], name: "index_inventory_sources_on_product_id", unique: true
    t.index ["store_id"], name: "index_inventory_sources_on_store_id"
    t.check_constraint "bottle_size_ml > 0 AND sealed_bottles >= 0 AND open_ml >= 0 AND open_ml <= bottle_size_ml", name: "inventory_source_nonnegative_balance"
  end

  create_table "navigation_items", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.string "custom_url"
    t.string "label", null: false
    t.string "link_type", default: "custom", null: false
    t.string "location", default: "header", null: false
    t.bigint "parent_id"
    t.integer "position", default: 0, null: false
    t.bigint "store_id", null: false
    t.bigint "target_id"
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_navigation_items_on_parent_id"
    t.index ["store_id", "location", "position"], name: "index_navigation_items_on_store_id_and_location_and_position"
    t.index ["store_id"], name: "index_navigation_items_on_store_id"
  end

  create_table "newsletter_subscribers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.bigint "store_id", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "email"], name: "index_newsletter_subscribers_on_store_id_and_email", unique: true
    t.index ["store_id"], name: "index_newsletter_subscribers_on_store_id"
  end

  create_table "order_items", force: :cascade do |t|
    t.bigint "bundle_id"
    t.datetime "created_at", null: false
    t.string "option_summary", default: "", null: false
    t.bigint "order_id", null: false
    t.string "product_title", null: false
    t.bigint "product_variant_id"
    t.integer "quantity", null: false
    t.string "sku", null: false
    t.bigint "store_id", null: false
    t.integer "total_cents", null: false
    t.integer "unit_price_cents", null: false
    t.datetime "updated_at", null: false
    t.index ["bundle_id"], name: "index_order_items_on_bundle_id"
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_variant_id"], name: "index_order_items_on_product_variant_id"
    t.index ["store_id"], name: "index_order_items_on_store_id"
    t.check_constraint "(product_variant_id IS NOT NULL) <> (bundle_id IS NOT NULL)", name: "order_item_single_merchandise"
  end

  create_table "orders", force: :cascade do |t|
    t.string "address_line_1", null: false
    t.string "address_line_2"
    t.string "city", null: false
    t.bigint "coupon_id"
    t.datetime "created_at", null: false
    t.string "customer_email", null: false
    t.bigint "customer_id"
    t.string "customer_name", null: false
    t.string "customer_phone", null: false
    t.integer "discount_cents", default: 0, null: false
    t.text "internal_notes"
    t.string "number", null: false
    t.string "payment_mode", default: "cod", null: false
    t.string "postcode", null: false
    t.string "shipping_carrier"
    t.integer "shipping_fee_cents", null: false
    t.string "state", null: false
    t.string "status", default: "placed", null: false
    t.bigint "store_id", null: false
    t.integer "subtotal_cents", null: false
    t.integer "total_cents", null: false
    t.string "tracking_number"
    t.datetime "updated_at", null: false
    t.index ["coupon_id"], name: "index_orders_on_coupon_id"
    t.index ["customer_id"], name: "index_orders_on_customer_id"
    t.index ["store_id", "customer_email"], name: "index_orders_on_store_id_and_customer_email"
    t.index ["store_id", "number"], name: "index_orders_on_store_id_and_number", unique: true
    t.index ["store_id", "status"], name: "index_orders_on_store_id_and_status"
    t.index ["store_id"], name: "index_orders_on_store_id"
  end

  create_table "page_sections", force: :cascade do |t|
    t.text "body"
    t.datetime "created_at", null: false
    t.string "cta_text"
    t.string "cta_url"
    t.boolean "enabled", default: true, null: false
    t.datetime "ends_at"
    t.integer "item_count", default: 4, null: false
    t.string "layout_style", default: "grid", null: false
    t.string "mobile_behavior", default: "show", null: false
    t.string "module_type", null: false
    t.string "page_key", null: false
    t.integer "position", default: 0, null: false
    t.string "region", default: "after", null: false
    t.jsonb "settings", default: {}, null: false
    t.string "spacing", default: "standard", null: false
    t.datetime "starts_at"
    t.bigint "static_page_id"
    t.bigint "store_id", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["static_page_id"], name: "index_page_sections_on_static_page_id"
    t.index ["store_id", "page_key", "position"], name: "index_page_sections_on_store_id_and_page_key_and_position"
    t.index ["store_id"], name: "index_page_sections_on_store_id"
  end

  create_table "product_option_values", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "product_option_id", null: false
    t.datetime "updated_at", null: false
    t.string "value", null: false
    t.index ["product_option_id", "value"], name: "index_option_values_on_option_and_value", unique: true
    t.index ["product_option_id"], name: "index_product_option_values_on_product_option_id"
  end

  create_table "product_options", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "name"], name: "index_product_options_on_product_id_and_name", unique: true
    t.index ["product_id"], name: "index_product_options_on_product_id"
  end

  create_table "product_recommendations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "position", default: 0, null: false
    t.bigint "product_id", null: false
    t.bigint "recommended_product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "recommended_product_id"], name: "index_product_recommendations_on_pair", unique: true
    t.index ["product_id"], name: "index_product_recommendations_on_product_id"
    t.index ["recommended_product_id"], name: "index_product_recommendations_on_recommended_product_id"
  end

  create_table "product_variant_values", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "product_option_value_id", null: false
    t.bigint "product_variant_id", null: false
    t.datetime "updated_at", null: false
    t.index ["product_option_value_id"], name: "index_variant_values_on_option_value"
    t.index ["product_variant_id", "product_option_value_id"], name: "index_variant_values_on_variant_and_value", unique: true
    t.index ["product_variant_id"], name: "index_product_variant_values_on_product_variant_id"
  end

  create_table "product_variants", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.string "barcode"
    t.integer "compare_at_price_cents"
    t.datetime "created_at", null: false
    t.string "inventory_strategy", default: "unit", null: false
    t.string "option_signature"
    t.integer "price_cents", null: false
    t.bigint "product_id", null: false
    t.string "sku", null: false
    t.integer "stock_quantity", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "volume_ml"
    t.integer "weight_grams"
    t.index ["product_id", "inventory_strategy"], name: "index_product_variants_on_product_id_and_inventory_strategy"
    t.index ["product_id", "option_signature"], name: "index_variants_on_product_and_option_signature", unique: true, where: "(option_signature IS NOT NULL)"
    t.index ["product_id", "sku"], name: "index_product_variants_on_product_id_and_sku", unique: true
    t.index ["product_id"], name: "index_product_variants_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.jsonb "attributes_data", default: {}, null: false
    t.datetime "created_at", null: false
    t.boolean "demo", default: false, null: false
    t.text "description"
    t.string "image_position", default: "center", null: false
    t.string "image_size", default: "cover", null: false
    t.text "seo_description"
    t.string "seo_title"
    t.string "slug", null: false
    t.string "status", default: "draft", null: false
    t.bigint "store_id", null: false
    t.string "tags", default: [], null: false, array: true
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "slug"], name: "index_products_on_store_id_and_slug", unique: true
    t.index ["store_id"], name: "index_products_on_store_id"
    t.index ["tags"], name: "index_products_on_tags", using: :gin
  end

  create_table "reviews", force: :cascade do |t|
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.bigint "product_id", null: false
    t.integer "rating", null: false
    t.string "status", default: "pending", null: false
    t.bigint "store_id", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_reviews_on_customer_id"
    t.index ["product_id", "customer_id"], name: "index_reviews_on_product_id_and_customer_id", unique: true
    t.index ["product_id"], name: "index_reviews_on_product_id"
    t.index ["store_id", "product_id", "status"], name: "index_reviews_on_store_id_and_product_id_and_status"
    t.index ["store_id"], name: "index_reviews_on_store_id"
  end

  create_table "section_bundles", force: :cascade do |t|
    t.bigint "bundle_id", null: false
    t.datetime "created_at", null: false
    t.bigint "page_section_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["bundle_id"], name: "index_section_bundles_on_bundle_id"
    t.index ["page_section_id", "bundle_id"], name: "index_section_bundles_on_page_section_id_and_bundle_id", unique: true
    t.index ["page_section_id"], name: "index_section_bundles_on_page_section_id"
  end

  create_table "section_collections", force: :cascade do |t|
    t.bigint "collection_id", null: false
    t.datetime "created_at", null: false
    t.bigint "page_section_id", null: false
    t.integer "position", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["collection_id"], name: "index_section_collections_on_collection_id"
    t.index ["page_section_id", "collection_id"], name: "index_section_collections_on_page_section_id_and_collection_id", unique: true
    t.index ["page_section_id"], name: "index_section_collections_on_page_section_id"
  end

  create_table "section_products", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "page_section_id", null: false
    t.integer "position", default: 0, null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["page_section_id", "product_id"], name: "index_section_products_on_page_section_id_and_product_id", unique: true
    t.index ["page_section_id"], name: "index_section_products_on_page_section_id"
    t.index ["product_id"], name: "index_section_products_on_product_id"
  end

  create_table "static_pages", force: :cascade do |t|
    t.boolean "active", default: false, null: false
    t.text "body"
    t.datetime "created_at", null: false
    t.text "seo_description"
    t.string "seo_title"
    t.string "slug", null: false
    t.bigint "store_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["store_id", "slug"], name: "index_static_pages_on_store_id_and_slug", unique: true
    t.index ["store_id"], name: "index_static_pages_on_store_id"
  end

  create_table "stores", force: :cascade do |t|
    t.string "accent_color", default: "#d1b784", null: false
    t.string "announcement_text"
    t.boolean "cod_enabled", default: true, null: false
    t.integer "cod_shipping_fee_cents", default: 15000, null: false
    t.string "contact_email"
    t.datetime "created_at", null: false
    t.string "currency", default: "INR", null: false
    t.string "custom_domain"
    t.boolean "default_delivery_enabled", default: true, null: false
    t.integer "free_shipping_threshold_cents", default: 99900, null: false
    t.string "locale", default: "en", null: false
    t.string "name", null: false
    t.integer "prepaid_shipping_fee_cents", default: 10000, null: false
    t.string "primary_color", default: "#101722", null: false
    t.integer "processing_days", default: 2, null: false
    t.integer "recommendation_count", default: 4, null: false
    t.boolean "recommendation_exclude_unavailable", default: true, null: false
    t.boolean "recommendation_fallback_enabled", default: true, null: false
    t.boolean "show_name_with_logo", default: false, null: false
    t.jsonb "social_links", default: {}, null: false
    t.string "status", default: "active", null: false
    t.string "subdomain", null: false
    t.string "tagline"
    t.string "text_color", default: "#f5f1e9", null: false
    t.datetime "updated_at", null: false
    t.boolean "whatsapp_enabled", default: false, null: false
    t.string "whatsapp_message", default: "Hello, I have a question about your products.", null: false
    t.string "whatsapp_number"
    t.index ["custom_domain"], name: "index_stores_on_custom_domain", unique: true
    t.index ["subdomain"], name: "index_stores_on_subdomain", unique: true
  end

  create_table "wishlist_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "customer_id", null: false
    t.bigint "product_id", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_id", "product_id"], name: "index_wishlist_items_on_customer_id_and_product_id", unique: true
    t.index ["customer_id"], name: "index_wishlist_items_on_customer_id"
    t.index ["product_id"], name: "index_wishlist_items_on_product_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_users", "stores"
  add_foreign_key "bundle_items", "bundles"
  add_foreign_key "bundle_items", "product_variants"
  add_foreign_key "bundles", "stores"
  add_foreign_key "cart_items", "bundles"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "product_variants"
  add_foreign_key "cart_items", "stores"
  add_foreign_key "carts", "stores"
  add_foreign_key "collection_products", "collections"
  add_foreign_key "collection_products", "products"
  add_foreign_key "collections", "stores"
  add_foreign_key "coupon_redemptions", "coupons"
  add_foreign_key "coupon_redemptions", "orders"
  add_foreign_key "coupon_targets", "collections"
  add_foreign_key "coupon_targets", "coupons"
  add_foreign_key "coupon_targets", "product_variants"
  add_foreign_key "coupon_targets", "products"
  add_foreign_key "coupons", "stores"
  add_foreign_key "customer_addresses", "customers"
  add_foreign_key "customers", "stores"
  add_foreign_key "delivery_rules", "stores"
  add_foreign_key "inventory_movements", "admin_users"
  add_foreign_key "inventory_movements", "inventory_sources"
  add_foreign_key "inventory_movements", "orders"
  add_foreign_key "inventory_movements", "product_variants"
  add_foreign_key "inventory_movements", "stores"
  add_foreign_key "inventory_sources", "products"
  add_foreign_key "inventory_sources", "stores"
  add_foreign_key "navigation_items", "navigation_items", column: "parent_id"
  add_foreign_key "navigation_items", "stores"
  add_foreign_key "newsletter_subscribers", "stores"
  add_foreign_key "order_items", "bundles"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "product_variants"
  add_foreign_key "order_items", "stores"
  add_foreign_key "orders", "coupons"
  add_foreign_key "orders", "customers"
  add_foreign_key "orders", "stores"
  add_foreign_key "page_sections", "static_pages"
  add_foreign_key "page_sections", "stores"
  add_foreign_key "product_option_values", "product_options"
  add_foreign_key "product_options", "products"
  add_foreign_key "product_recommendations", "products"
  add_foreign_key "product_recommendations", "products", column: "recommended_product_id"
  add_foreign_key "product_variant_values", "product_option_values"
  add_foreign_key "product_variant_values", "product_variants"
  add_foreign_key "product_variants", "products"
  add_foreign_key "products", "stores"
  add_foreign_key "reviews", "customers"
  add_foreign_key "reviews", "products"
  add_foreign_key "reviews", "stores"
  add_foreign_key "section_bundles", "bundles"
  add_foreign_key "section_bundles", "page_sections"
  add_foreign_key "section_collections", "collections"
  add_foreign_key "section_collections", "page_sections"
  add_foreign_key "section_products", "page_sections"
  add_foreign_key "section_products", "products"
  add_foreign_key "static_pages", "stores"
  add_foreign_key "wishlist_items", "customers"
  add_foreign_key "wishlist_items", "products"
end
