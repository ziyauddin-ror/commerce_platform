class Admin::CollectionsController < Admin::BaseController
  before_action :set_collection, only: [:edit, :update, :destroy]
  before_action :load_products, only: [:new, :create, :edit, :update]

  def index
    @collections = current_store.collections.order(:position, :id)
  end

  def new
    @collection = current_store.collections.new
  end

  def create
    @collection = current_store.collections.new(collection_params)
    save_collection(:new)
  end

  def edit; end

  def update
    @collection.assign_attributes(collection_params)
    save_collection(:edit)
  end

  def destroy
    @collection.destroy!
    redirect_to admin_collections_path, notice: "Collection removed."
  end

  private

  def set_collection
    @collection = current_store.collections.find(params[:id])
  end

  def load_products
    @products = current_store.products.order(:title)
  end

  def collection_params
    params.require(:collection).permit(:title, :slug, :description, :active, :position, :image)
  end

  def save_collection(template)
    ids = Array(params.dig(:collection, :product_ids)).reject(&:blank?).map(&:to_i).uniq
    products = @products.index_by(&:id)
    if ids.any? { |id| !products.key?(id) }
      @collection.errors.add(:base, "Choose products from this store")
      return render template, status: :unprocessable_entity
    end

    Collection.transaction do
      @collection.save!
      @collection.collection_products.destroy_all
      ids.each_with_index do |id, index|
        @collection.collection_products.create!(product: products.fetch(id), position: index)
      end
    end
    redirect_to admin_collections_path, notice: "Collection saved."
  rescue ActiveRecord::RecordInvalid => error
    @collection.errors.add(:base, error.message) if @collection.errors.empty?
    render template, status: :unprocessable_entity
  end
end
