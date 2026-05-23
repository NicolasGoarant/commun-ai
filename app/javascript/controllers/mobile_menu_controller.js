import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "overlay"]

  toggle() {
    const isOpen = !this.panelTarget.classList.contains("translate-x-full")

    if (isOpen) {
      this.panelTarget.classList.add("translate-x-full")
      this.overlayTarget.classList.add("hidden")
      document.body.style.overflow = ""
    } else {
      this.panelTarget.classList.remove("translate-x-full")
      this.overlayTarget.classList.remove("hidden")
      document.body.style.overflow = "hidden"
    }
  }

  disconnect() {
    document.body.style.overflow = ""
  }
}
