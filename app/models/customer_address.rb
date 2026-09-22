class CustomerAddress < ApplicationRecord
  belongs_to :customer
  validates :label, :address_line_1, :city, :state, :postcode, presence: true
  validates :postcode, format: { with: /\A\d{6}\z/ }
end
