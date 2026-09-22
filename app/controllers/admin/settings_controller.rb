class Admin::SettingsController < Admin::BaseController
  def show
    @store = current_store
  end

  def update
    @store = current_store
    if @store.update(settings_params)
      redirect_to admin_settings_path, notice: "Settings saved."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def settings_params
    params.require(:store).permit(:name, :currency, :locale, :custom_domain,
      :free_shipping_threshold_cents, :prepaid_shipping_fee_cents, :cod_shipping_fee_cents,
      :whatsapp_number, :whatsapp_message, :whatsapp_enabled, :announcement_text,
      :tagline, :primary_color, :accent_color, :contact_email, :processing_days,
      :cod_enabled, :logo, :recommendation_count, :recommendation_fallback_enabled,
      :recommendation_exclude_unavailable, :text_color, :social_instagram,
      :social_facebook, :social_youtube, :default_delivery_enabled, :show_name_with_logo)
  end
end
