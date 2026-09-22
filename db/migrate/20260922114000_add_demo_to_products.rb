class AddDemoToProducts < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :demo, :boolean, null: false, default: false
  end
end
