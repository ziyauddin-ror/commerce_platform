class CreateBundles < ActiveRecord::Migration[8.1]
  def change
    create_table :bundles do |t|
      t.references :store, null: false, foreign_key: true
      t.string :title, null: false
      t.string :slug, null: false
      t.text :description
      t.integer :price_cents, null: false
      t.integer :compare_at_price_cents
      t.datetime :starts_at
      t.datetime :ends_at
      t.boolean :active, null: false, default: false
      t.boolean :featured, null: false, default: false
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :bundles, [:store_id, :slug], unique: true

    create_table :bundle_items do |t|
      t.references :bundle, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 1
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :bundle_items, [:bundle_id, :product_variant_id], unique: true

    change_column_null :cart_items, :product_variant_id, true
    add_reference :cart_items, :bundle, foreign_key: true
    add_index :cart_items, [:cart_id, :bundle_id], unique: true, where: "bundle_id IS NOT NULL"
    add_check_constraint :cart_items,
      "(product_variant_id IS NOT NULL) <> (bundle_id IS NOT NULL)", name: "cart_item_single_merchandise"

    change_column_null :order_items, :product_variant_id, true
    add_reference :order_items, :bundle, foreign_key: true
    add_check_constraint :order_items,
      "(product_variant_id IS NOT NULL) <> (bundle_id IS NOT NULL)", name: "order_item_single_merchandise"
  end
end
