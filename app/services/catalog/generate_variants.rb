require "set"

module Catalog
  class GenerateVariants
    def initialize(product:)
      @product = product
    end

    def call
      options = @product.product_options.includes(:product_option_values).order(:position, :id).to_a
      return if options.empty?

      values_by_option = options.map { |option| option.product_option_values.select(&:active?) }
      return if values_by_option.any?(&:empty?)

      existing = @product.product_variants.pluck(:option_signature).to_set
      values_by_option.first.product(*values_by_option.drop(1)).each do |combination|
        signature = combination.map(&:id).sort.join("-")
        next if existing.include?(signature)

        variant = @product.product_variants.new(
          sku: "#{@product.slug}-#{signature}", price_cents: 0,
          stock_quantity: 0, active: false
        )
        combination.each do |value|
          variant.product_variant_values.build(product_option_value: value)
        end
        variant.save!
        existing.add(signature)
      end
    end
  end
end
