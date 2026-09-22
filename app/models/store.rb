class Store < ApplicationRecord
  include ValidatedMedia
  after_create :create_starter_home_section
  has_many :products, dependent: :destroy
  has_many :carts, dependent: :destroy
  has_many :orders, dependent: :restrict_with_error
  has_many :admin_users, dependent: :destroy
  has_many :page_sections, dependent: :destroy
  has_many :coupons, dependent: :destroy
  has_many :delivery_rules, dependent: :destroy
  has_many :bundles, dependent: :destroy
  has_many :collections, dependent: :destroy
  has_many :customers, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :static_pages, dependent: :destroy
  has_many :navigation_items, dependent: :destroy
  has_many :newsletter_subscribers, dependent: :destroy
  has_many :inventory_sources, dependent: :destroy
  has_many :inventory_movements, dependent: :restrict_with_error

  has_one_attached :logo

  validates :name, :subdomain, :currency, :locale, presence: true
  validates :subdomain, uniqueness: true
  validates :custom_domain, uniqueness: true, allow_blank: true
  validates :free_shipping_threshold_cents, :prepaid_shipping_fee_cents, :cod_shipping_fee_cents,
            numericality: { greater_than_or_equal_to: 0 }
  validates :processing_days, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :recommendation_count, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 24 }
  validates :primary_color, :accent_color, :text_color, format: { with: /\A#[0-9a-fA-F]{6}\z/ }
  validate :safe_social_links
  validate :valid_whatsapp_number
  validate -> { validate_media(logo) }

  %w[instagram facebook youtube].each do |network|
    define_method("social_#{network}") { social_links[network] }
    define_method("social_#{network}=") do |value|
      self.social_links = social_links.merge(network => value.to_s.strip.presence).compact
    end
  end

  def delivery_for(postcode)
    code = postcode.to_s.strip
    return nil unless code.match?(/\A\d{6}\z/)

    rule = delivery_rules.where(active: true).to_a.select { |candidate| candidate.matches?(code) }
                         .max_by { |candidate| [candidate.pincode_pattern.delete_suffix("*").length,
                                                candidate.pincode_pattern.end_with?("*") ? 0 : 1,
                                                candidate.position] }
    {
      serviceable: rule ? rule.serviceable? : default_delivery_enabled?,
      cod_available: cod_enabled? && (rule ? rule.cod_available? : true),
      cod_shipping_fee_cents: rule&.cod_shipping_fee_cents || cod_shipping_fee_cents,
      processing_days: rule&.processing_days || processing_days
    }
  end

  def shipping_fee_cents(subtotal_cents:, postcode: nil, payment_mode: "cod")
    if free_shipping_threshold_cents.positive? && subtotal_cents >= free_shipping_threshold_cents
      return 0
    end

    delivery = delivery_for(postcode) if postcode.present?
    if payment_mode == "cod"
      delivery&.dig(:cod_shipping_fee_cents) || cod_shipping_fee_cents
    else
      prepaid_shipping_fee_cents
    end
  end

  private

  def safe_social_links
    social_links.each_value do |url|
      errors.add(:social_links, "must use HTTPS") unless url.to_s.match?(/\Ahttps:\/\//i)
    end
  end

  def valid_whatsapp_number
    return unless whatsapp_enabled?

    digits = whatsapp_number.to_s.gsub(/\D/, "")
    errors.add(:whatsapp_number, "must include country code and 8 to 15 digits") unless digits.length.between?(8, 15)
  end

  def create_starter_home_section
    page_sections.create!(page_key: "home", module_type: "product_grid", title: "Products", item_count: 8)
    [["Shop", "shop"], ["Wishlist", "wishlist"], ["Account", "account"]].each_with_index do |(label, link_type), position|
      navigation_items.create!(label: label, link_type: link_type, position: position)
    end
  end
end
