class CreateStaticPagesAndSectionCollections < ActiveRecord::Migration[8.1]
  def change
    create_table :static_pages do |t|
      t.references :store, null: false, foreign_key: true
      t.string :title, null: false
      t.string :slug, null: false
      t.text :body
      t.string :seo_title
      t.text :seo_description
      t.boolean :active, null: false, default: false
      t.timestamps
    end
    add_index :static_pages, [:store_id, :slug], unique: true
    add_reference :page_sections, :static_page, foreign_key: true

    create_table :section_collections do |t|
      t.references :page_section, null: false, foreign_key: true
      t.references :collection, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :section_collections, [:page_section_id, :collection_id], unique: true
  end
end
