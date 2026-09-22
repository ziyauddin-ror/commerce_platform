class Admin::PageSectionsController < Admin::BaseController
  before_action :set_section, only: [:edit, :update, :destroy]
  before_action :load_products, only: [:new, :create, :edit, :update]

  def index
    @page_key = PageSection::PAGE_KEYS.include?(params[:page_key]) ? params[:page_key] : "home"
    @sections = current_store.page_sections.where(page_key: @page_key).order(:position, :id)
  end

  def new
    @section = current_store.page_sections.new(page_key: params[:page_key] || "home")
  end

  def create
    @section = current_store.page_sections.new(section_params)
    save_section(:new)
  end

  def edit; end

  def update
    @section.assign_attributes(section_params)
    save_section(:edit)
  end

  def destroy
    @section.destroy!
    redirect_to admin_page_sections_path(page_key: @section.page_key), notice: "Section removed."
  end

  private

  def set_section
    @section = current_store.page_sections.find(params[:id])
  end

  def load_products
    @products = current_store.products.order(:title)
    @bundles = current_store.bundles.order(:title)
    @collections = current_store.collections.order(:title)
    @static_pages = current_store.static_pages.order(:title)
  end

  def section_params
    params.require(:page_section).permit(:page_key, :module_type, :region, :position, :enabled,
      :title, :body, :cta_text, :cta_url, :item_count, :layout_style, :starts_at,
      :ends_at, :desktop_media, :mobile_media, :spacing, :mobile_behavior, :static_page_id)
  end

  def save_section(template)
    product_ids = Array(params.dig(:page_section, :product_ids)).reject(&:blank?).map(&:to_i).uniq
    products = current_store.products.where(id: product_ids).index_by(&:id)
    bundle_ids = Array(params.dig(:page_section, :bundle_ids)).reject(&:blank?).map(&:to_i).uniq
    bundles = current_store.bundles.where(id: bundle_ids).index_by(&:id)
    collection_ids = Array(params.dig(:page_section, :collection_ids)).reject(&:blank?).map(&:to_i).uniq
    collections = current_store.collections.where(id: collection_ids).index_by(&:id)
    if products.length != product_ids.length || bundles.length != bundle_ids.length || collections.length != collection_ids.length
      @section.errors.add(:base, "Choose products from this store")
      return render template, status: :unprocessable_entity
    end
    if @section.static_page_id.present? && !current_store.static_pages.exists?(id: @section.static_page_id)
      @section.errors.add(:static_page, "must belong to this store")
      return render template, status: :unprocessable_entity
    end

    PageSection.transaction do
      @section.save!
      @section.section_products.destroy_all
      product_ids.each_with_index do |id, index|
        @section.section_products.create!(product: products.fetch(id), position: index)
      end
      @section.section_bundles.destroy_all
      bundle_ids.each_with_index do |id, index|
        @section.section_bundles.create!(bundle: bundles.fetch(id), position: index)
      end
      @section.section_collections.destroy_all
      collection_ids.each_with_index do |id, index|
        @section.section_collections.create!(collection: collections.fetch(id), position: index)
      end
    end
    redirect_to admin_page_sections_path(page_key: @section.page_key), notice: "Section saved."
  rescue ActiveRecord::RecordInvalid => error
    @section.errors.add(:base, error.message) if @section.errors.empty?
    render template, status: :unprocessable_entity
  end
end
