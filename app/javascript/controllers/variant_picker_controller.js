import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["choice", "price", "comparePrice", "stock", "submit", "variantId"]
  static values = { variants: Array, currency: String }

  connect() {
    const first = this.variantsValue.find((variant) => variant.stock_quantity > 0) || this.variantsValue[0]
    this.selectedValues = new Set(first?.option_value_ids || [])
    this.render()
  }

  choose(event) {
    const { optionId, valueId } = event.currentTarget.dataset
    this.choiceTargets
      .filter((choice) => choice.dataset.optionId === optionId)
      .forEach((choice) => this.selectedValues.delete(Number(choice.dataset.valueId)))
    this.selectedValues.add(Number(valueId))
    this.render()
  }

  render() {
    this.choiceTargets.forEach((choice) => {
      choice.setAttribute("aria-pressed", this.selectedValues.has(Number(choice.dataset.valueId)))
    })

    const variant = this.variantsValue.find((candidate) =>
      candidate.option_value_ids.length === this.selectedValues.size &&
      candidate.option_value_ids.every((id) => this.selectedValues.has(id))
    )
    this.variantIdTarget.value = variant?.id || ""
    this.priceTarget.textContent = variant ? this.format(variant.price_cents) : "Unavailable"
    this.comparePriceTarget.textContent = variant?.compare_at_price_cents
      ? this.format(variant.compare_at_price_cents)
      : ""
    this.stockTarget.textContent = variant
      ? (variant.stock_quantity > 0 ? "In stock" : "Out of stock")
      : "Combination unavailable"
    this.submitTarget.disabled = !variant || variant.stock_quantity < 1
    this.dispatch("changed", { detail: { imageUrl: variant?.image_url || null } })
  }

  format(cents) {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: this.currencyValue,
      maximumFractionDigits: 2
    }).format(cents / 100)
  }
}
