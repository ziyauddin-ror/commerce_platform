class CreateNewsletterSubscribers < ActiveRecord::Migration[8.1]
  def change
    create_table :newsletter_subscribers do |t|
      t.references :store, null: false, foreign_key: true
      t.string :email, null: false
      t.timestamps
    end
    add_index :newsletter_subscribers, [:store_id, :email], unique: true
  end
end
