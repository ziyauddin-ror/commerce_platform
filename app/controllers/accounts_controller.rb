class AccountsController < ApplicationController
  before_action :require_customer!

  def show
    @sections = current_store.page_sections.where(page_key: "account").visible_now.order(:position, :id)
    @orders = current_customer.orders.order(created_at: :desc).limit(20)
    @addresses = current_customer.customer_addresses.order(default_address: :desc, created_at: :desc)
  end
end
