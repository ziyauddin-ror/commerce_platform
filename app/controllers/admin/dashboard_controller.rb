class Admin::DashboardController < Admin::BaseController
  def show
    @products_count = current_store.products.count
    @orders_count = current_store.orders.count
    @recent_orders = current_store.orders.order(created_at: :desc).limit(5)
  end
end
