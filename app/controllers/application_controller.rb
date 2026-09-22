class ApplicationController < ActionController::Base
  layout :site_layout
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  before_action :set_current_store, unless: :devise_controller?
  helper_method :current_store, :current_cart, :current_customer

  private

  attr_reader :current_store

  def site_layout
    devise_controller? ? "admin_auth" : "application"
  end

  def after_sign_in_path_for(resource)
    resource.is_a?(AdminUser) ? admin_root_path : super
  end

  def after_sign_out_path_for(resource_or_scope)
    resource_or_scope == :admin_user ? new_admin_user_session_path : super
  end

  def current_cart
    return unless session[:cart_id]

    @current_cart ||= current_store.carts.find_by(id: session[:cart_id])
  end

  def current_customer
    return unless session[:customer_id]

    @current_customer ||= current_store.customers.find_by(id: session[:customer_id])
  end

  def ensure_cart
    @current_cart = current_cart || current_store.carts.create!
    session[:cart_id] = @current_cart.id
    @current_cart
  end

  def require_customer!
    return if current_customer

    redirect_to new_customer_session_path, alert: "Sign in to continue."
  end

  def merge_guest_wishlist(customer)
    ids = Array(session[:wishlist_product_ids]).map(&:to_i)
    current_store.products.published.where(id: ids).find_each do |product|
      customer.wishlist_items.find_or_create_by!(product: product)
    end
  end

  def set_current_store
    if controller_path.start_with?("admin/") && current_admin_user
      @current_store = current_admin_user.store
      return
    end

    stores = Store.where(status: "active")
    @current_store = stores.find_by(custom_domain: request.host.downcase)
    @current_store ||= stores.find_by(subdomain: request.subdomains.first) if request.subdomains.any?
    @current_store ||= stores.find_by(subdomain: ENV["DEFAULT_STORE_SUBDOMAIN"]) if request.local? && ENV["DEFAULT_STORE_SUBDOMAIN"].present?
    @current_store ||= stores.first if request.local? && stores.limit(2).count == 1
    raise ActiveRecord::RecordNotFound, "Store not found" unless @current_store
  end
end
