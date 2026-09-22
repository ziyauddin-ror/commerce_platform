class Admin::NewsletterSubscribersController < Admin::BaseController
  def index
    @subscribers = current_store.newsletter_subscribers.order(created_at: :desc).limit(500)
  end

  def destroy
    current_store.newsletter_subscribers.find(params[:id]).destroy!
    redirect_to admin_newsletter_subscribers_path, notice: "Subscriber removed."
  end
end
