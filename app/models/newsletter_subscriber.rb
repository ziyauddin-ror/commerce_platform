class NewsletterSubscriber < ApplicationRecord
  belongs_to :store
  before_validation { self.email = email.to_s.strip.downcase }
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: { scope: :store_id }
end
