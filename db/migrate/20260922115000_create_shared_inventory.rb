class CreateSharedInventory < ActiveRecord::Migration[8.1]
  def change
    create_table :inventory_sources do |t|
      t.references :store, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true, index: { unique: true }
      t.integer :bottle_size_ml, null: false
      t.integer :sealed_bottles, null: false, default: 0
      t.integer :open_ml, null: false, default: 0
      t.boolean :partial_enabled, null: false, default: false
      t.integer :partial_threshold_ml
      t.integer :partial_minimum_ml, null: false, default: 1
      t.integer :partial_reserve_ml, null: false, default: 0
      t.string :partial_label, null: false, default: "Partial Bottle"
      t.string :partial_pricing_mode, null: false, default: "fixed"
      t.integer :partial_price_per_ml_cents
      t.boolean :partial_auto_show, null: false, default: true
      t.integer :lock_version, null: false, default: 0
      t.timestamps
    end
    add_check_constraint :inventory_sources,
      "bottle_size_ml > 0 AND sealed_bottles >= 0 AND open_ml >= 0 AND open_ml <= bottle_size_ml",
      name: "inventory_source_nonnegative_balance"

    add_column :product_variants, :inventory_strategy, :string, null: false, default: "unit"
    add_column :product_variants, :volume_ml, :integer
    add_index :product_variants, [:product_id, :inventory_strategy]

    create_table :inventory_movements do |t|
      t.references :store, null: false, foreign_key: true
      t.references :inventory_source, foreign_key: true
      t.references :product_variant, foreign_key: true
      t.references :order, foreign_key: true
      t.references :admin_user, foreign_key: true
      t.integer :change_amount, null: false
      t.integer :balance_after, null: false
      t.string :unit, null: false
      t.string :reason, null: false
      t.text :note
      t.timestamps
    end
    add_index :inventory_movements, [:store_id, :created_at]
  end
end
