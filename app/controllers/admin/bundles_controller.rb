class Admin::BundlesController < Admin::BaseController
  before_action :set_bundle, only: [:edit, :update, :destroy, :duplicate]
  before_action :load_variants, only: [:new, :create, :edit, :update]

  def index
    @bundles = current_store.bundles.order(:position, :id)
  end

  def new
    @bundle = current_store.bundles.new
  end

  def create
    @bundle = current_store.bundles.new(bundle_params)
    save_bundle(:new)
  end

  def edit; end

  def update
    @bundle.assign_attributes(bundle_params)
    save_bundle(:edit)
  end

  def destroy
    if @bundle.destroy
      redirect_to admin_bundles_path, notice: "Bundle removed."
    else
      redirect_to admin_bundles_path, alert: @bundle.errors.full_messages.to_sentence
    end
  end

  def duplicate
    copy = current_store.bundles.new(@bundle.attributes.except("id", "created_at", "updated_at"))
    copy.title = "#{@bundle.title} copy"
    copy.slug = "#{@bundle.slug}-copy-#{SecureRandom.hex(3)}"
    copy.active = false
    Bundle.transaction do
      copy.save!
      @bundle.bundle_items.each do |item|
        copy.bundle_items.create!(product_variant: item.product_variant,
          quantity: item.quantity, position: item.position)
      end
      @bundle.images.each { |image| copy.images.attach(image.blob) }
    end
    redirect_to edit_admin_bundle_path(copy), notice: "Bundle duplicated as inactive."
  end

  private

  def set_bundle
    @bundle = current_store.bundles.find(params[:id])
  end

  def load_variants
    @variants = ProductVariant.joins(:product).where(products: { store_id: current_store.id })
                              .includes(:product, :product_option_values).order("products.title", "product_variants.id")
  end

  def bundle_params
    params.require(:bundle).permit(:title, :slug, :description, :price_cents,
      :compare_at_price_cents, :starts_at, :ends_at, :active, :featured, :position, images: [])
  end

  def save_bundle(template)
    ids = Array(params.dig(:bundle, :variant_ids)).reject(&:blank?).map(&:to_i).uniq
    variants = @variants.index_by(&:id)
    if ids.empty? || ids.any? { |id| !variants.key?(id) }
      @bundle.errors.add(:base, "Choose at least one variant from this store")
      return render template, status: :unprocessable_entity
    end

    quantities = params.dig(:bundle, :quantities) || {}
    Bundle.transaction do
      @bundle.save!
      @bundle.bundle_items.destroy_all
      ids.each_with_index do |id, index|
        @bundle.bundle_items.create!(product_variant: variants.fetch(id),
          quantity: quantities[id.to_s].to_i, position: index)
      end
    end
    redirect_to admin_bundles_path, notice: "Bundle saved."
  rescue ActiveRecord::RecordInvalid => error
    @bundle.errors.add(:base, error.message) if @bundle.errors.empty?
    render template, status: :unprocessable_entity
  end
end
