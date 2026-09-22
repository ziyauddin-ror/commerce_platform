module Inventory
  class Demand
    class Unavailable < StandardError; end

    def initialize(quantities:)
      @quantities = quantities
      @sources = nil
    end

    def lock_sources!
      ids = shared_requirements.keys
      @sources = InventorySource.where(id: ids).order(:id).lock.index_by(&:id)
    end

    def available?
      return false unless @quantities.all? do |variant, quantity|
        quantity.positive? && variant.active? && variant.product.status == "published" &&
          variant.product_option_values.length == variant.product.product_options.length &&
          variant.product_option_values.all?(&:active?)
      end
      return false unless @quantities.all? do |variant, quantity|
        if variant.inventory_strategy == "unit"
          variant.stock_quantity >= quantity
        else
          source = sources[variant.product.inventory_source&.id]
          source && source.store_id == variant.product.store_id && source.available_quantity(variant).positive?
        end
      end

      shared_requirements.all? do |id, requirements|
        source = sources[id]
        source && source.fulfillable?(requirements)
      end
    end

    def price_for(variant)
      return variant.price_cents unless variant.inventory_strategy == "partial_bottle"

      sources.fetch(variant.product.inventory_source.id).partial_price_cents(variant)
    end

    def consume!(order:)
      raise Unavailable, "Inventory is no longer available." unless available?

      @quantities.each do |variant, quantity|
        next unless variant.inventory_strategy == "unit"

        variant.update!(stock_quantity: variant.stock_quantity - quantity)
        InventoryMovement.create!(store: order.store, product_variant: variant, order: order,
          change_amount: -quantity, balance_after: variant.stock_quantity, unit: "unit", reason: "sale")
      end
      shared_requirements.each do |id, requirements|
        sources.fetch(id).consume!(requirements, order: order)
      end
    end

    private

    def sources
      @sources ||= InventorySource.where(id: shared_requirements.keys).index_by(&:id)
    end

    def shared_requirements
      @shared_requirements ||= @quantities.each_with_object({}) do |(variant, quantity), grouped|
        next if variant.inventory_strategy == "unit"

        source = variant.product.inventory_source
        (grouped[source&.id] ||= {})[variant] = quantity
      end
    end
  end
end
