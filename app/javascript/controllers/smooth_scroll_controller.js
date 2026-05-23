import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  scrollTo(event) {
    event.preventDefault()
    const href = event.currentTarget.getAttribute("href")
    if (!href || !href.startsWith("#")) return

    const target = document.querySelector(href)
    if (!target) return

    target.scrollIntoView({
      behavior: "smooth",
      block: "start"
    })
  }
}
