class CreateCustomersAndWishlists < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.references :store, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :phone
      t.timestamps
    end
    add_index :customers, [:store_id, :email], unique: true

    create_table :customer_addresses do |t|
      t.references :customer, null: false, foreign_key: true
      t.string :label, null: false, default: "Home"
      t.string :address_line_1, null: false
      t.string :address_line_2
      t.string :city, null: false
      t.string :state, null: false
      t.string :postcode, null: false
      t.boolean :default_address, null: false, default: false
      t.timestamps
    end

    create_table :wishlist_items do |t|
      t.references :customer, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.timestamps
    end
    add_index :wishlist_items, [:customer_id, :product_id], unique: true

    add_reference :orders, :customer, foreign_key: true
    add_column :orders, :tracking_number, :string
    add_column :orders, :shipping_carrier, :string
    add_column :orders, :internal_notes, :text
  end
end
