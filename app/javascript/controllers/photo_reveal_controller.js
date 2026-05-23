import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["grid"]

  connect() {
    setTimeout(() => this.revealCells(), 300)
  }

  revealCells() {
    const cells = this.gridTarget.querySelectorAll(".reveal-cell")
    this.allCells = Array.from(cells)
    const totalCells = this.allCells.length

    const indices = Array.from({ length: totalCells }, (_, i) => i)
    this.shuffle(indices)

    const totalDuration = 1500
    const delayBetweenCells = totalDuration / totalCells

    indices.forEach((cellIndex, order) => {
      setTimeout(() => {
        this.allCells[cellIndex].classList.add("is-revealed")
      }, order * delayBetweenCells)
    })

    setTimeout(() => {
      this.startRandomScintillements()
    }, totalDuration + 800)
  }

  startRandomScintillements() {
    this.scintillementInterval = setInterval(() => {
      const nombreDeCellules = Math.random() > 0.7 ? 2 : 1

      for (let i = 0; i < nombreDeCellules; i++) {
        const indexAleatoire = Math.floor(Math.random() * this.allCells.length)
        const cellule = this.allCells[indexAleatoire]

        cellule.classList.remove("is-revealed")

        setTimeout(() => {
          cellule.classList.add("is-revealed")
        }, 250 + Math.random() * 150)
      }
    }, 4000 + Math.random() * 4000)
  }

  shuffle(array) {
    for (let i = array.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [array[i], array[j]] = [array[j], array[i]]
    }
  }

  disconnect() {
    if (this.scintillementInterval) {
      clearInterval(this.scintillementInterval)
    }
  }
}
