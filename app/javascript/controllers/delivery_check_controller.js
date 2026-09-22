import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["postcode", "result"]
  static values = { url: String, currency: String, subtotalCents: Number }

  async check() {
    const postcode = this.postcodeTarget.value.trim()
    if (!/^\d{6}$/.test(postcode)) {
      this.resultTarget.textContent = "Enter a six-digit pincode."
      return
    }

    try {
      const query = new URLSearchParams({ postcode })
      if (this.hasSubtotalCentsValue) query.set("subtotal_cents", this.subtotalCentsValue)
      const response = await fetch(`${this.urlValue}?${query}`)
      const delivery = await response.json()
      if (!response.ok || !delivery.serviceable) {
        this.resultTarget.textContent = delivery.message || "Delivery is unavailable for this pincode."
      } else if (!delivery.cod_available) {
        this.resultTarget.textContent = "Cash on delivery is unavailable for this pincode."
      } else {
        const fee = new Intl.NumberFormat(undefined, { style: "currency", currency: this.currencyValue })
          .format(delivery.cod_shipping_fee_cents / 100)
        this.resultTarget.textContent = `Delivery available. COD shipping ${fee}.`
      }
    } catch {
      this.resultTarget.textContent = "Could not check delivery right now."
    }
  }

  reset() {
    this.resultTarget.textContent = ""
  }
}
