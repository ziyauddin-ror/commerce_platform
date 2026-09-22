class CreateSectionBundles < ActiveRecord::Migration[8.1]
  def change
    create_table :section_bundles do |t|
      t.references :page_section, null: false, foreign_key: true
      t.references :bundle, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :section_bundles, [:page_section_id, :bundle_id], unique: true
  end
end
