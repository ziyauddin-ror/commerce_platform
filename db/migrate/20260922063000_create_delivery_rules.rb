class CreateDeliveryRules < ActiveRecord::Migration[8.1]
  def change
    create_table :delivery_rules do |t|
      t.references :store, null: false, foreign_key: true
      t.string :pincode_pattern, null: false
      t.boolean :serviceable, null: false, default: true
      t.boolean :cod_available, null: false, default: true
      t.integer :cod_shipping_fee_cents
      t.integer :processing_days
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :delivery_rules, [:store_id, :pincode_pattern], unique: true
  end
end
