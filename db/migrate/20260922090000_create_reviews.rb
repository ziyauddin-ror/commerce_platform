class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.references :store, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.references :customer, null: false, foreign_key: true
      t.integer :rating, null: false
      t.string :title
      t.text :body, null: false
      t.string :status, null: false, default: "pending"
      t.timestamps
    end
    add_index :reviews, [:store_id, :product_id, :status]
    add_index :reviews, [:product_id, :customer_id], unique: true
  end
end
