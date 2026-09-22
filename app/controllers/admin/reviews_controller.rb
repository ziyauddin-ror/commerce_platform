class Admin::ReviewsController < Admin::BaseController
  before_action :set_review, only: [:show, :update]

  def index
    @reviews = current_store.reviews.includes(:product, :customer).order(created_at: :desc)
    @reviews = @reviews.where(status: params[:status]) if Review::STATUSES.include?(params[:status])
    @reviews = @reviews.limit(100)
  end

  def show; end

  def update
    if @review.update(params.require(:review).permit(:status))
      redirect_to admin_review_path(@review), notice: "Review updated."
    else
      redirect_to admin_review_path(@review), alert: @review.errors.full_messages.to_sentence
    end
  end

  private

  def set_review
    @review = current_store.reviews.find(params[:id])
  end
end
