class Customer < ApplicationRecord
  belongs_to :store
  has_many :customer_addresses, dependent: :destroy
  has_many :wishlist_items, dependent: :destroy
  has_many :orders, dependent: :nullify
  has_many :reviews, dependent: :destroy
  has_secure_password

  before_validation :normalize_email
  validates :name, :email, presence: true
  validates :email, uniqueness: { scope: :store_id }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, allow_nil: true

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
