import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    target: Number,
    duration: { type: Number, default: 1500 }
  }

  connect() {
    this.observer = new IntersectionObserver((entries) => {
      entries.forEach(entry => {
        if (entry.isIntersecting) {
          this.animate()
          this.observer.unobserve(entry.target)
        }
      })
    }, { threshold: 0.5 })

    this.observer.observe(this.element)
  }

  animate() {
    const start = 0
    const end = this.targetValue
    const duration = this.durationValue
    const startTime = performance.now()

    const update = (now) => {
      const elapsed = now - startTime
      const progress = Math.min(elapsed / duration, 1)
      const eased = 1 - Math.pow(1 - progress, 3)
      const current = Math.floor(start + (end - start) * eased)
      this.element.textContent = current

      if (progress < 1) requestAnimationFrame(update)
      else this.element.textContent = end
    }

    requestAnimationFrame(update)
  }

  disconnect() {
    this.observer?.disconnect()
  }
}
