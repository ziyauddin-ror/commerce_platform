class CreateCoupons < ActiveRecord::Migration[8.1]
  def change
    create_table :coupons do |t|
      t.references :store, null: false, foreign_key: true
      t.string :code, null: false
      t.boolean :automatic, null: false, default: false
      t.string :discount_type, null: false
      t.integer :value, null: false, default: 0
      t.integer :minimum_subtotal_cents
      t.integer :maximum_discount_cents
      t.datetime :starts_at
      t.datetime :ends_at
      t.integer :usage_limit
      t.integer :per_customer_limit
      t.boolean :first_order_only, null: false, default: false
      t.boolean :cod_only, null: false, default: false
      t.boolean :prepaid_only, null: false, default: false
      t.boolean :active, null: false, default: true
      t.boolean :stackable, null: false, default: false
      t.timestamps
    end
    add_index :coupons, [:store_id, :code], unique: true

    create_table :coupon_products do |t|
      t.references :coupon, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.boolean :excluded, null: false, default: false
      t.timestamps
    end
    add_index :coupon_products, [:coupon_id, :product_id], unique: true

    add_reference :orders, :coupon, foreign_key: true
    add_column :orders, :discount_cents, :integer, null: false, default: 0
    create_table :coupon_redemptions do |t|
      t.references :coupon, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true, index: { unique: true }
      t.string :customer_email, null: false
      t.timestamps
    end
    add_index :coupon_redemptions, [:coupon_id, :customer_email]
  end
end
