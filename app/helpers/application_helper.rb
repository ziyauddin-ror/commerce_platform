module ApplicationHelper
  def safe_section_cta_url(section)
    url = section.cta_url.to_s.strip
    return if url.blank? || url.include?("\\") || url.match?(/[[:cntrl:]]/)
    return url if url.start_with?("/") && !url.start_with?("//")

    uri = URI.parse(url)
    url if uri.is_a?(URI::HTTPS) && uri.host.present? && uri.userinfo.nil?
  rescue URI::InvalidURIError
    nil
  end

  def whatsapp_url(message: current_store.whatsapp_message)
    number = current_store.whatsapp_number.to_s.gsub(/\D/, "")
    "https://wa.me/#{number}?text=#{ERB::Util.url_encode(message.to_s)}"
  end

  def money(cents)
    unit = current_store.currency == "INR" ? "₹" : current_store.currency
    number_to_currency(cents.to_i / 100.0, unit: unit)
  end

  def product_image_style(product, variant = nil)
    image = variant&.image&.attached? ? variant.image : product.images.first
    return "" unless image

    "--product-image: url('#{url_for(image)}'); --product-position: #{product.image_position}; --product-image-size: #{product.image_size}"
  end

  def bundle_image_style(bundle)
    image = bundle.images.first
    image ? "--product-image: url('#{url_for(image)}'); --product-image-size: cover" : ""
  end
end
