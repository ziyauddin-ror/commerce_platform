class CreateNavigationItems < ActiveRecord::Migration[8.1]
  def change
    create_table :navigation_items do |t|
      t.references :store, null: false, foreign_key: true
      t.references :parent, foreign_key: { to_table: :navigation_items }
      t.string :location, null: false, default: "header"
      t.string :label, null: false
      t.string :link_type, null: false, default: "custom"
      t.bigint :target_id
      t.string :custom_url
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :navigation_items, [:store_id, :location, :position]
  end
end
