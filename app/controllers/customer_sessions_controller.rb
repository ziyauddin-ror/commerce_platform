class CustomerSessionsController < ApplicationController
  def new; end

  def create
    customer = current_store.customers.find_by(email: params[:email].to_s.strip.downcase)
    if customer&.authenticate(params[:password])
      cart_id = session[:cart_id]
      merge_guest_wishlist(customer)
      reset_session
      session[:cart_id] = cart_id if cart_id
      session[:customer_id] = customer.id
      redirect_to account_path, notice: "Welcome back."
    else
      flash.now[:alert] = "Email or password is incorrect."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:customer_id)
    redirect_to root_path, notice: "Signed out."
  end
end
