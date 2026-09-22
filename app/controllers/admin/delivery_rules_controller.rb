class Admin::DeliveryRulesController < Admin::BaseController
  before_action :set_rule, only: [:edit, :update, :destroy]

  def index
    @rules = current_store.delivery_rules.order(:position, :id)
  end

  def new
    @rule = current_store.delivery_rules.new
  end

  def create
    @rule = current_store.delivery_rules.new(rule_params)
    if @rule.save
      redirect_to admin_delivery_rules_path, notice: "Delivery rule created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @rule.update(rule_params)
      redirect_to admin_delivery_rules_path, notice: "Delivery rule updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @rule.destroy!
    redirect_to admin_delivery_rules_path, notice: "Delivery rule removed."
  end

  private

  def set_rule
    @rule = current_store.delivery_rules.find(params[:id])
  end

  def rule_params
    params.require(:delivery_rule).permit(:pincode_pattern, :serviceable, :cod_available,
      :cod_shipping_fee_cents, :processing_days, :active, :position)
  end
end
