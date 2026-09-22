class AddProductImagePresentation < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :image_size, :string, null: false, default: "cover"
    add_column :products, :image_position, :string, null: false, default: "center"
  end
end
