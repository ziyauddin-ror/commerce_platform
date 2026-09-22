class AddDefaultDeliverySetting < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :default_delivery_enabled, :boolean, null: false, default: true
  end
end
