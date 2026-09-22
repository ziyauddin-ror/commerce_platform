class Admin::CustomersController < Admin::BaseController
  def index
    @customers = current_store.customers.order(created_at: :desc)
    if params[:q].present?
      query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q].strip)}%"
      @customers = @customers.where("name ILIKE :q OR email ILIKE :q", q: query)
    end
    @customers = @customers.limit(100)
  end

  def show
    @customer = current_store.customers.find(params[:id])
    @orders = @customer.orders.order(created_at: :desc).limit(50)
  end
end
