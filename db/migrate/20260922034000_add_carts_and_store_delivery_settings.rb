class AddCartsAndStoreDeliverySettings < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :free_shipping_threshold_cents, :integer, null: false, default: 99_900
    add_column :stores, :prepaid_shipping_fee_cents, :integer, null: false, default: 10_000
    add_column :stores, :cod_shipping_fee_cents, :integer, null: false, default: 15_000
    add_column :stores, :whatsapp_number, :string
    add_column :stores, :whatsapp_message, :string, null: false, default: "Hello, I have a question about your products."

    create_table :carts do |t|
      t.references :store, null: false, foreign_key: true
      t.timestamps
    end

    create_table :cart_items do |t|
      t.references :store, null: false, foreign_key: true
      t.references :cart, null: false, foreign_key: true
      t.references :product_variant, null: false, foreign_key: true
      t.integer :quantity, null: false, default: 1
      t.timestamps
    end
    add_index :cart_items, [:cart_id, :product_variant_id], unique: true
  end
end
