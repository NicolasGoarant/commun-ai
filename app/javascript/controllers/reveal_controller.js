import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    if (this.isInViewport()) {
      this.element.classList.add("is-visible")
      return
    }

    this.observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          entry.target.classList.add("is-visible")
          this.observer.unobserve(entry.target)
        }
      })
    }, { threshold: 0.1, rootMargin: "0px 0px -50px 0px" })

    this.observer.observe(this.element)
  }

  isInViewport() {
    const rect = this.element.getBoundingClientRect()
    return rect.top < window.innerHeight && rect.bottom > 0
  }

  disconnect() {
    this.observer?.disconnect()
  }
}
