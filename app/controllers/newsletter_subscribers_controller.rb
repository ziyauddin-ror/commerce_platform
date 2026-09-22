class NewsletterSubscribersController < ApplicationController
  def create
    current_store.newsletter_subscribers.find_or_create_by!(email: params[:email].to_s.strip.downcase)
    redirect_back fallback_location: root_path, notice: "Thanks for joining us."
  rescue ActiveRecord::RecordInvalid
    redirect_back fallback_location: root_path, alert: "Enter a valid email address."
  end
end
