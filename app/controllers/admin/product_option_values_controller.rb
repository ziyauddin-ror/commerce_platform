class Admin::ProductOptionValuesController < Admin::BaseController
  before_action :set_context
  before_action :set_value, only: [:edit, :update, :destroy]

  def new
    @value = @option.product_option_values.new
  end

  def create
    @value = @option.product_option_values.new(value_params)
    if @value.save
      Catalog::GenerateVariants.new(product: @product).call
      redirect_to admin_product_path(@product), notice: "Option value created. Set price and stock on its new variants."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @value.update(value_params)
      Catalog::GenerateVariants.new(product: @product).call if @value.active?
      redirect_to admin_product_path(@product), notice: "Option value updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @value.destroy
      redirect_to admin_product_path(@product), notice: "Option value removed."
    else
      redirect_to admin_product_path(@product), alert: @value.errors.full_messages.to_sentence
    end
  end

  private

  def set_context
    @product = current_store.products.find(params[:product_id])
    @option = @product.product_options.find(params[:option_id])
  end

  def set_value
    @value = @option.product_option_values.find(params[:id])
  end

  def value_params
    params.require(:product_option_value).permit(:value, :position, :active)
  end
end
