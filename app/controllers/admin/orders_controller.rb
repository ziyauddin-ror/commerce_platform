class Admin::OrdersController < Admin::BaseController
  before_action :set_order, only: [:show, :update]

  def index
    @orders = current_store.orders.order(created_at: :desc)
    @orders = @orders.where(status: params[:status]) if Order::STATUSES.include?(params[:status])
    if params[:q].present?
      query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q].strip)}%"
      @orders = @orders.where("number ILIKE :q OR customer_email ILIKE :q", q: query)
    end
    @orders = @orders.limit(100)
  end

  def show
    @items = @order.order_items.includes(:product_variant)
  end

  def update
    if @order.update(params.require(:order).permit(:status, :tracking_number, :shipping_carrier, :internal_notes))
      redirect_to admin_order_path(@order), notice: "Order updated."
    else
      redirect_to admin_order_path(@order), alert: @order.errors.full_messages.to_sentence
    end
  end

  private

  def set_order
    @order = current_store.orders.find(params[:id])
  end
end
