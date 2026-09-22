class Admin::InventorySourcesController < Admin::BaseController
  before_action :set_product

  def new
    @source = @product.build_inventory_source(store: current_store)
  end

  def create
    @source = @product.build_inventory_source(source_params.merge(store: current_store))
    save_source(:new)
  end

  def edit
    @source = @product.inventory_source || raise(ActiveRecord::RecordNotFound)
  end

  def update
    @source = @product.inventory_source || raise(ActiveRecord::RecordNotFound)
    save_source(:edit)
  end

  private

  def set_product
    @product = current_store.products.find(params[:product_id])
  end

  def source_params
    params.require(:inventory_source).permit(:bottle_size_ml, :sealed_bottles, :open_ml,
      :partial_enabled, :partial_threshold_ml, :partial_minimum_ml, :partial_reserve_ml,
      :partial_label, :partial_pricing_mode, :partial_price_per_ml_cents, :partial_auto_show)
  end

  def save_source(template)
    InventorySource.transaction do
      @source.lock! if @source.persisted?
      previous_total = @source.persisted? ? @source.total_ml : 0
      @source.assign_attributes(source_params) if @source.persisted?
      @source.save!
      change = @source.total_ml - previous_total
      if change != 0
        @source.inventory_movements.create!(store: current_store, admin_user: current_admin_user,
          unit: "ml", reason: params.dig(:inventory_source, :reason).presence || "adjustment",
          note: params.dig(:inventory_source, :note), change_amount: change,
          balance_after: @source.total_ml)
      end
    end
    redirect_to admin_product_path(@product), notice: "Inventory source saved."
  rescue ActiveRecord::RecordInvalid => error
    @source.errors.add(:base, error.message) if @source.errors.empty?
    render template, status: :unprocessable_entity
  end
end
