class Admin::BaseController < ApplicationController
  before_action :authenticate_admin_user!
  before_action :authorize_store!
  layout "admin"

  private

  def authorize_store!
    raise ActiveRecord::RecordNotFound unless current_admin_user.store_id == current_store.id
  end
end
