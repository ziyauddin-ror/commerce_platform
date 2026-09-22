class AddLogoNameSetting < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :show_name_with_logo, :boolean, null: false, default: false
  end
end
