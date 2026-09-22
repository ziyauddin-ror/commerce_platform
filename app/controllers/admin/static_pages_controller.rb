class Admin::StaticPagesController < Admin::BaseController
  before_action :set_page, only: [:edit, :update, :destroy]

  def index
    @pages = current_store.static_pages.order(:title)
  end

  def new
    @page = current_store.static_pages.new
  end

  def create
    @page = current_store.static_pages.new(page_params)
    if @page.save
      redirect_to admin_static_pages_path, notice: "Page created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @page.update(page_params)
      redirect_to admin_static_pages_path, notice: "Page updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @page.destroy!
    redirect_to admin_static_pages_path, notice: "Page removed."
  end

  private

  def set_page
    @page = current_store.static_pages.find(params[:id])
  end

  def page_params
    params.require(:static_page).permit(:title, :slug, :body, :seo_title, :seo_description, :active)
  end
end
