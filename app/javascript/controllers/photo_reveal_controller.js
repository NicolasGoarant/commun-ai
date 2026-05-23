import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["grid"]

  connect() {
    setTimeout(() => this.revealCells(), 300)
  }

  revealCells() {
    const cells = this.gridTarget.querySelectorAll(".reveal-cell")
    const totalCells = cells.length

    const indices = Array.from({ length: totalCells }, (_, i) => i)
    this.shuffle(indices)

    const totalDuration = 1500
    const delayBetweenCells = totalDuration / totalCells

    indices.forEach((cellIndex, order) => {
      setTimeout(() => {
        cells[cellIndex].classList.add("is-revealed")
      }, order * delayBetweenCells)
    })

    setTimeout(() => {
      this.gridTarget.style.display = "none"
    }, totalDuration + 700)
  }

  shuffle(array) {
    for (let i = array.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [array[i], array[j]] = [array[j], array[i]]
    }
  }
}
