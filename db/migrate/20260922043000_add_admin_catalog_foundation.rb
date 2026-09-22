class AddAdminCatalogFoundation < ActiveRecord::Migration[8.1]
  def change
    create_table :admin_users do |t|
      t.references :store, null: false, foreign_key: true
      t.string :email, null: false, default: ""
      t.string :encrypted_password, null: false, default: ""
      t.string :reset_password_token
      t.datetime :reset_password_sent_at
      t.datetime :remember_created_at
      t.timestamps
    end
    add_index :admin_users, :email, unique: true
    add_index :admin_users, :reset_password_token, unique: true

    add_column :products, :seo_title, :string
    add_column :products, :seo_description, :text
    add_column :products, :attributes_data, :jsonb, null: false, default: {}
    add_column :product_option_values, :active, :boolean, null: false, default: true
    add_column :product_variants, :active, :boolean, null: false, default: true
    add_column :stores, :whatsapp_enabled, :boolean, null: false, default: false
    add_column :stores, :announcement_text, :string
    add_column :stores, :tagline, :string
    add_column :stores, :primary_color, :string, null: false, default: "#101722"
    add_column :stores, :accent_color, :string, null: false, default: "#d1b784"
    add_column :stores, :contact_email, :string
    add_column :stores, :processing_days, :integer, null: false, default: 2
    add_column :stores, :cod_enabled, :boolean, null: false, default: true
  end
end
