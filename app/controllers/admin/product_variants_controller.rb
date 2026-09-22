class Admin::ProductVariantsController < Admin::BaseController
  before_action :set_product
  before_action :set_variant, only: [:edit, :update, :destroy]

  def new
    @variant = @product.product_variants.new
    load_values
  end

  def create
    @variant = @product.product_variants.new(variant_params)
    save_variant(:new, "Variant created.")
  end

  def edit
    load_values
  end

  def update
    @variant.assign_attributes(variant_params)
    save_variant(:edit, "Variant updated.")
  end

  def destroy
    if @variant.destroy
      redirect_to admin_product_path(@product), notice: "Variant removed."
    else
      redirect_to admin_product_path(@product), alert: @variant.errors.full_messages.to_sentence
    end
  end

  private

  def set_product
    @product = current_store.products.find(params[:product_id])
  end

  def set_variant
    @variant = @product.product_variants.find(params[:id])
  end

  def load_values
    @options = @product.product_options.includes(:product_option_values).order(:position, :id)
  end

  def variant_params
    params.require(:product_variant).permit(:sku, :price_cents, :compare_at_price_cents,
      :stock_quantity, :barcode, :weight_grams, :active, :image, :inventory_strategy, :volume_ml)
  end

  def save_variant(template, notice)
    values = Array(params.dig(:product_variant, :option_value_ids)).reject(&:blank?)
    allowed = @product.product_options.joins(:product_option_values)
                      .where(product_option_values: { id: values }).pluck("product_option_values.id")
    unless values.uniq.length == allowed.uniq.length && values.length == allowed.length
      @variant.errors.add(:base, "Choose valid option values for this product")
      load_values
      return render template, status: :unprocessable_entity
    end

    ProductVariant.transaction do
      if @variant.new_record?
        ProductOptionValue.where(id: allowed).each do |value|
          @variant.product_variant_values.build(product_option_value: value)
        end
      else
        @variant.product_option_value_ids = allowed
      end
      @variant.save!
    end
    redirect_to admin_product_path(@product), notice: notice
  rescue ActiveRecord::RecordInvalid => error
    @variant.errors.add(:base, error.message) if @variant.errors.empty?
    load_values
    render template, status: :unprocessable_entity
  end
end
