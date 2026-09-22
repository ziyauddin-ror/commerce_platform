class Admin::NavigationItemsController < Admin::BaseController
  before_action :set_item, only: [:edit, :update, :destroy]
  before_action :load_choices, only: [:new, :create, :edit, :update]

  def index
    @items = current_store.navigation_items.includes(:parent).order(:location, :position, :id)
  end

  def new
    @item = current_store.navigation_items.new
  end

  def create
    @item = current_store.navigation_items.new(item_params)
    save(:new)
  end

  def edit; end

  def update
    @item.assign_attributes(item_params)
    save(:edit)
  end

  def destroy
    @item.destroy!
    redirect_to admin_navigation_items_path, notice: "Menu item removed."
  end

  private

  def set_item
    @item = current_store.navigation_items.find(params[:id])
  end

  def load_choices
    @parents = current_store.navigation_items.where(parent_id: nil).where.not(id: @item&.id).order(:location, :position)
    @targets = {
      "product" => current_store.products.order(:title).map { |record| [record.title, record.id] },
      "collection" => current_store.collections.order(:title).map { |record| [record.title, record.id] },
      "bundle" => current_store.bundles.order(:title).map { |record| [record.title, record.id] },
      "static_page" => current_store.static_pages.order(:title).map { |record| [record.title, record.id] }
    }
  end

  def item_params
    params.require(:navigation_item).permit(:label, :location, :link_type, :target_id, :custom_url, :position, :active, :parent_id)
  end

  def save(template)
    if @item.save
      redirect_to admin_navigation_items_path, notice: "Menu item saved."
    else
      render template, status: :unprocessable_entity
    end
  end
end
