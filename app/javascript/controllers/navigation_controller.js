import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["menu", "toggle", "backdrop"]

  connect() {
    this.close()
    this.onKeydown = (event) => {
      if (event.key === "Escape" && this.menuTarget.classList.contains("is-open")) {
        this.close()
      }
    }
    document.addEventListener("keydown", this.onKeydown)
  }

  disconnect() {
    document.removeEventListener("keydown", this.onKeydown)
    document.body.classList.remove("menu-open")
  }

  toggle() {
    if (this.menuTarget.classList.contains("is-open")) {
      this.close()
    } else {
      this.menuTarget.classList.add("is-open")
      this.backdropTarget.hidden = false
      this.toggleTarget.setAttribute("aria-expanded", "true")
      document.body.classList.add("menu-open")
      this.menuTarget.querySelector(".menu-drawer-heading button")?.focus()
    }
  }

  closeOnLink(event) {
    if (event.target.closest("a")) this.close()
  }

  close() {
    const restoreFocus = this.menuTarget.contains(document.activeElement)
    this.menuTarget.classList.remove("is-open")
    this.backdropTarget.hidden = true
    this.toggleTarget.setAttribute("aria-expanded", "false")
    document.body.classList.remove("menu-open")
    if (restoreFocus) this.toggleTarget.focus()
  }
}
