class AdminUser < ApplicationRecord
  belongs_to :store
  devise :database_authenticatable, :recoverable, :rememberable, :validatable
end
