class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: [:show, :edit, :update, :destroy]
  before_action :load_collections, only: [:new, :create, :edit, :update]

  def index
    @products = current_store.products.order(created_at: :desc).limit(100)
  end

  def show
    @options = @product.product_options.includes(:product_option_values).order(:position, :id)
    @variants = @product.product_variants.includes(:product_option_values).order(:id)
  end

  def new
    @product = current_store.products.new
  end

  def create
    @product = current_store.products.new(product_params)
    save_product(:new, "Product created.")
  end

  def edit; end

  def update
    @product.assign_attributes(product_params)
    save_product(:edit, "Product updated.")
  end

  def destroy
    if @product.destroy
      redirect_to admin_products_path, notice: "Product removed."
    else
      redirect_to admin_product_path(@product), alert: @product.errors.full_messages.to_sentence
    end
  end

  private

  def set_product
    @product = current_store.products.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:title, :slug, :description, :status, :demo, :seo_title,
      :seo_description, :image_size, :image_position, :attributes_text, :tags_text, images: [], videos: [])
  end

  def load_collections
    @collections = current_store.collections.order(:title)
  end

  def save_product(template, notice)
    ids = Array(params.dig(:product, :collection_ids)).reject(&:blank?).map(&:to_i).uniq
    collections = @collections.index_by(&:id)
    if ids.any? { |id| !collections.key?(id) }
      @product.errors.add(:base, "Choose collections from this store")
      return render template, status: :unprocessable_entity
    end

    Product.transaction do
      @product.save!
      @product.collection_products.destroy_all
      ids.each_with_index do |id, index|
        @product.collection_products.create!(collection: collections.fetch(id), position: index)
      end
    end
    redirect_to admin_product_path(@product), notice: notice
  rescue ActiveRecord::RecordInvalid => error
    @product.errors.add(:base, error.message) if @product.errors.empty?
    render template, status: :unprocessable_entity
  end
end
