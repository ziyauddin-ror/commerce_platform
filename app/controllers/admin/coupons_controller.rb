class Admin::CouponsController < Admin::BaseController
  before_action :set_coupon, only: [:edit, :update, :destroy]
  before_action :load_targets, only: [:new, :create, :edit, :update]

  def index
    @coupons = current_store.coupons.order(created_at: :desc).limit(100)
  end

  def new
    @coupon = current_store.coupons.new(discount_type: "fixed")
  end

  def create
    @coupon = current_store.coupons.new(coupon_params)
    save_coupon(:new)
  end

  def edit; end

  def update
    @coupon.assign_attributes(coupon_params)
    save_coupon(:edit)
  end

  def destroy
    if @coupon.destroy
      redirect_to admin_coupons_path, notice: "Coupon removed."
    else
      redirect_to admin_coupons_path, alert: @coupon.errors.full_messages.to_sentence
    end
  end

  private

  def set_coupon
    @coupon = current_store.coupons.find(params[:id])
  end

  def load_targets
    @products = current_store.products.order(:title)
    @variants = ProductVariant.joins(:product).where(products: { store_id: current_store.id }).includes(:product, :product_option_values).order("products.title", :id)
    @collections = current_store.collections.order(:title)
    @tags = current_store.products.pluck(:tags).flatten.uniq.sort
  end

  def coupon_params
    params.require(:coupon).permit(:code, :automatic, :discount_type, :value,
      :minimum_subtotal_cents, :maximum_discount_cents, :starts_at, :ends_at,
      :usage_limit, :per_customer_limit, :first_order_only, :cod_only,
      :prepaid_only, :active, :stackable)
  end

  def save_coupon(template)
    targets = []
    { product: @products, product_variant: @variants, collection: @collections, tag: @tags }.each do |kind, available|
      included = Array(params.dig(:coupon, "included_#{kind}_ids")).reject(&:blank?).uniq
      excluded = Array(params.dig(:coupon, "excluded_#{kind}_ids")).reject(&:blank?).uniq
      allowed = available.map { |record| kind == :tag ? record : record.id.to_s }
      if ((included + excluded) - allowed).any? || (included & excluded).any?
        @coupon.errors.add(:base, "Choose valid, non-overlapping coupon targets from this store")
        return render template, status: :unprocessable_entity
      end
      included.each { |value| targets << { kind => kind == :tag ? value : value.to_i, excluded: false } }
      excluded.each { |value| targets << { kind => kind == :tag ? value : value.to_i, excluded: true } }
    end

    Coupon.transaction do
      @coupon.save!
      @coupon.coupon_targets.destroy_all
      targets.each { |attributes| @coupon.coupon_targets.create!(attributes) }
    end
    redirect_to admin_coupons_path, notice: "Coupon saved."
  rescue ActiveRecord::RecordInvalid => error
    @coupon.errors.add(:base, error.message) if @coupon.errors.empty?
    render template, status: :unprocessable_entity
  end
end
