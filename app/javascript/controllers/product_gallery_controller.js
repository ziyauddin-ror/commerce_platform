import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["frame", "thumb"]

  connect() {
    this.defaultIndex = 0
    this.show(0)
  }

  choose(event) {
    this.show(Number(event.currentTarget.dataset.index))
  }

  variantChanged(event) {
    const imageUrl = event.detail.imageUrl
    if (!imageUrl) return

    const index = this.thumbTargets.findIndex((thumb) => thumb.dataset.imageUrl === imageUrl)
    if (index >= 0) {
      this.show(index)
    } else {
      this.frameTarget.replaceChildren()
      const image = document.createElement("img")
      image.src = imageUrl
      image.alt = "Selected variant"
      image.style.objectPosition = "center"
      this.frameTarget.append(image)
      this.thumbTargets.forEach((thumb) => thumb.setAttribute("aria-pressed", "false"))
    }
  }

  show(index) {
    const thumb = this.thumbTargets[index]
    if (!thumb) return

    this.frameTarget.innerHTML = ""
    if (thumb.dataset.videoUrl) {
      const video = document.createElement("video")
      video.src = thumb.dataset.videoUrl
      video.controls = true
      video.playsInline = true
      this.frameTarget.append(video)
    } else {
      const image = document.createElement("img")
      image.src = thumb.dataset.imageUrl
      image.alt = thumb.dataset.alt
      image.style.objectPosition = this.frameTarget.dataset.imagePosition || "center"
      this.frameTarget.append(image)
    }
    this.thumbTargets.forEach((item) => item.setAttribute("aria-pressed", String(item === thumb)))
  }
}
