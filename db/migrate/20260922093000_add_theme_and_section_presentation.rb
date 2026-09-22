class AddThemeAndSectionPresentation < ActiveRecord::Migration[8.1]
  def change
    add_column :stores, :text_color, :string, null: false, default: "#f5f1e9"
    add_column :stores, :social_links, :jsonb, null: false, default: {}
    add_column :page_sections, :spacing, :string, null: false, default: "standard"
    add_column :page_sections, :mobile_behavior, :string, null: false, default: "show"
  end
end
