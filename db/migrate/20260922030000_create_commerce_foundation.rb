class CreateCommerceFoundation < ActiveRecord::Migration[8.1]
  def change
    create_table :stores do |t|
      t.string :name, null: false
      t.string :subdomain, null: false
      t.string :custom_domain
      t.string :currency, null: false, default: "INR"
      t.string :locale, null: false, default: "en"
      t.string :status, null: false, default: "active"
      t.timestamps
    end
    add_index :stores, :subdomain, unique: true
    add_index :stores, :custom_domain, unique: true

    create_table :products do |t|
      t.references :store, null: false, foreign_key: true
      t.string :title, null: false
      t.string :slug, null: false
      t.text :description
      t.string :status, null: false, default: "draft"
      t.timestamps
    end
    add_index :products, [:store_id, :slug], unique: true

    create_table :product_options do |t|
      t.references :product, null: false, foreign_key: true
      t.string :name, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :product_options, [:product_id, :name], unique: true

    create_table :product_option_values do |t|
      t.references :product_option, null: false, foreign_key: true
      t.string :value, null: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :product_option_values, [:product_option_id, :value], unique: true, name: "index_option_values_on_option_and_value"

    create_table :product_variants do |t|
      t.references :product, null: false, foreign_key: true
      t.string :sku, null: false
      t.integer :price_cents, null: false
      t.integer :compare_at_price_cents
      t.integer :stock_quantity, null: false, default: 0
      t.integer :weight_grams
      t.string :barcode
      t.timestamps
    end
    add_index :product_variants, [:product_id, :sku], unique: true

    create_table :product_variant_values do |t|
      t.references :product_variant, null: false, foreign_key: true
      t.references :product_option_value, null: false, foreign_key: true, index: { name: "index_variant_values_on_option_value" }
      t.timestamps
    end
    add_index :product_variant_values, [:product_variant_id, :product_option_value_id], unique: true, name: "index_variant_values_on_variant_and_value"
  end
end
