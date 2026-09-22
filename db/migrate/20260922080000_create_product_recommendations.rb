class CreateProductRecommendations < ActiveRecord::Migration[8.1]
  def change
    create_table :product_recommendations do |t|
      t.references :product, null: false, foreign_key: true
      t.references :recommended_product, null: false, foreign_key: { to_table: :products }
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :product_recommendations, [:product_id, :recommended_product_id], unique: true,
              name: "index_product_recommendations_on_pair"
    add_column :stores, :recommendation_count, :integer, null: false, default: 4
    add_column :stores, :recommendation_fallback_enabled, :boolean, null: false, default: true
    add_column :stores, :recommendation_exclude_unavailable, :boolean, null: false, default: true
  end
end
