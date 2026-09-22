class CreateCollectionsAndProductTags < ActiveRecord::Migration[8.1]
  def change
    create_table :collections do |t|
      t.references :store, null: false, foreign_key: true
      t.string :title, null: false
      t.string :slug, null: false
      t.text :description
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :collections, [:store_id, :slug], unique: true

    create_table :collection_products do |t|
      t.references :collection, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :collection_products, [:collection_id, :product_id], unique: true

    add_column :products, :tags, :string, array: true, null: false, default: []
    add_index :products, :tags, using: :gin
  end
end
