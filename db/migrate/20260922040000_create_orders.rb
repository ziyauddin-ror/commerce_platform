class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :store, null: false, foreign_key: true
      t.string :number, null: false
      t.string :status, null: false, default: "placed"
      t.string :payment_mode, null: false, default: "cod"
      t.string :customer_name, null: false
      t.string :customer_email, null: false
      t.string :customer_phone, null: false
      t.string :address_line_1, null: false
      t.string :address_line_2
      t.string :city, null: false
      t.string :state, null: false
      t.string :postcode, null: false
      t.integer :subtotal_cents, null: false
      t.integer :shipping_fee_cents, null: false
      t.integer :total_cents, null: false
      t.timestamps
    end
    add_index :orders, [:store_id, :number], unique: true
    add_index :orders, [:store_id, :customer_email]
    add_index :orders, [:store_id, :status]

    create_table :order_items do |t|
      t.references :store, null: false, foreign_key: true
      t.references :order, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.string :product_title, null: false
      t.string :sku, null: false
      t.string :option_summary, null: false, default: ""
      t.integer :unit_price_cents, null: false
      t.integer :quantity, null: false
      t.integer :total_cents, null: false
      t.timestamps
    end
  end
end
