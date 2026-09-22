class CustomerAddressesController < ApplicationController
  before_action :require_customer!
  before_action :set_address, only: [:edit, :update, :destroy]

  def index
    @addresses = current_customer.customer_addresses.order(default_address: :desc, created_at: :desc)
  end

  def new
    @address = current_customer.customer_addresses.new
  end

  def create
    @address = current_customer.customer_addresses.new(address_params)
    save_address(:new)
  end

  def edit; end

  def update
    @address.assign_attributes(address_params)
    save_address(:edit)
  end

  def destroy
    @address.destroy!
    redirect_to customer_addresses_path, notice: "Address removed."
  end

  private

  def set_address
    @address = current_customer.customer_addresses.find(params[:id])
  end

  def address_params
    params.require(:customer_address).permit(:label, :address_line_1, :address_line_2,
      :city, :state, :postcode, :default_address)
  end

  def save_address(template)
    CustomerAddress.transaction do
      if @address.default_address?
        current_customer.customer_addresses.where.not(id: @address.id).update_all(default_address: false)
      end
      @address.save!
    end
    redirect_to customer_addresses_path, notice: "Address saved."
  rescue ActiveRecord::RecordInvalid
    render template, status: :unprocessable_entity
  end
end
