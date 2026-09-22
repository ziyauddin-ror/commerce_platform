class CustomersController < ApplicationController
  def new
    @customer = current_store.customers.new
  end

  def create
    @customer = current_store.customers.new(customer_params)
    if @customer.save
      cart_id = session[:cart_id]
      merge_guest_wishlist(@customer)
      reset_session
      session[:cart_id] = cart_id if cart_id
      session[:customer_id] = @customer.id
      redirect_to account_path, notice: "Account created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def customer_params
    params.require(:customer).permit(:name, :email, :phone, :password, :password_confirmation)
  end
end
