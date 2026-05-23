import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel"]

  toggle() {
    if (this.panelTarget.classList.contains("hidden")) {
      this.panelTarget.classList.remove("hidden")
      this.panelTarget.classList.add("flex")
      document.body.style.overflow = "hidden"
    } else {
      this.panelTarget.classList.remove("flex")
      this.panelTarget.classList.add("hidden")
      document.body.style.overflow = ""
    }
  }

  disconnect() {
    document.body.style.overflow = ""
  }
}
