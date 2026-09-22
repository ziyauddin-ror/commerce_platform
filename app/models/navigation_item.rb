class NavigationItem < ApplicationRecord
  LINK_TYPES = %w[home shop search wishlist account product collection bundle static_page custom].freeze
  LOCATIONS = %w[header footer].freeze

  belongs_to :store
  belongs_to :parent, class_name: "NavigationItem", optional: true
  has_many :children, class_name: "NavigationItem", foreign_key: :parent_id, dependent: :nullify

  validates :label, presence: true
  validates :location, inclusion: { in: LOCATIONS }
  validates :link_type, inclusion: { in: LINK_TYPES }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :valid_destination
  validate :valid_parent

  scope :visible, -> { where(active: true).order(:position, :id) }

  def destination
    case link_type
    when "home" then "/"
    when "shop" then "/shop"
    when "search" then "/search"
    when "wishlist" then "/wishlist"
    when "account" then "/account"
    when "product" then "/products/#{store.products.find_by(id: target_id)&.slug}"
    when "collection" then "/collections/#{store.collections.find_by(id: target_id)&.slug}"
    when "bundle" then "/bundles/#{store.bundles.find_by(id: target_id)&.slug}"
    when "static_page" then "/pages/#{store.static_pages.find_by(id: target_id)&.slug}"
    else custom_url
    end
  end

  def destination_available?
    case link_type
    when "static_page" then store.static_pages.exists?(id: target_id, active: true)
    when "product" then store.products.exists?(id: target_id, status: "published")
    when "collection" then store.collections.exists?(id: target_id, active: true)
    when "bundle" then store.bundles.available_now.exists?(id: target_id)
    else true
    end
  end

  private

  def valid_destination
    scope = { "product" => :products, "collection" => :collections,
              "bundle" => :bundles, "static_page" => :static_pages }[link_type]
    if scope && !store&.public_send(scope)&.exists?(id: target_id)
      errors.add(:target_id, "must belong to this store")
    elsif link_type == "custom" && !custom_url.to_s.match?(%r{\A(/(?!/)[^\s]*|https://[^\s]+)\z}i)
      errors.add(:custom_url, "must be a site path or HTTPS URL")
    end
  end

  def valid_parent
    return unless parent

    errors.add(:parent, "must be a top-level item in the same menu") unless
      parent.store_id == store_id && parent.location == location && parent.parent_id.nil? && parent.id != id
  end
end
