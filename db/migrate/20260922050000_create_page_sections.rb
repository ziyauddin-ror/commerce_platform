class CreatePageSections < ActiveRecord::Migration[8.1]
  def change
    create_table :page_sections do |t|
      t.references :store, null: false, foreign_key: true
      t.string :page_key, null: false
      t.string :module_type, null: false
      t.string :region, null: false, default: "after"
      t.integer :position, null: false, default: 0
      t.boolean :enabled, null: false, default: true
      t.string :title
      t.text :body
      t.string :cta_text
      t.string :cta_url
      t.integer :item_count, null: false, default: 4
      t.string :layout_style, null: false, default: "grid"
      t.datetime :starts_at
      t.datetime :ends_at
      t.jsonb :settings, null: false, default: {}
      t.timestamps
    end
    add_index :page_sections, [:store_id, :page_key, :position]

    create_table :section_products do |t|
      t.references :page_section, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :section_products, [:page_section_id, :product_id], unique: true
  end
end
