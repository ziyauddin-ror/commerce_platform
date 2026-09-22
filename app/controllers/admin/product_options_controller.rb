class Admin::ProductOptionsController < Admin::BaseController
  before_action :set_product
  before_action :set_option, only: [:edit, :update, :destroy]

  def new
    @option = @product.product_options.new
  end

  def create
    @option = @product.product_options.new(option_params)
    if @option.save
      Catalog::GenerateVariants.new(product: @product).call
      redirect_to admin_product_path(@product), notice: "Option created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @option.update(option_params)
      redirect_to admin_product_path(@product), notice: "Option updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @option.destroy
      redirect_to admin_product_path(@product), notice: "Option removed."
    else
      redirect_to admin_product_path(@product), alert: @option.errors.full_messages.to_sentence
    end
  end

  private

  def set_product
    @product = current_store.products.find(params[:product_id])
  end

  def set_option
    @option = @product.product_options.find(params[:id])
  end

  def option_params
    params.require(:product_option).permit(:name, :position)
  end
end
