import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["bouton", "boutonTous"]

  connect() {
    this.domaineActif = null
  }

  filtrerTout() {
    this.domaineActif = null
    this.updateBoutons()
    this.dispatchFiltre(null)
  }

  filtrerDomaine(event) {
    const bouton = event.currentTarget
    const domaine = bouton.dataset.domaine

    if (this.domaineActif === domaine) {
      this.filtrerTout()
      return
    }

    this.domaineActif = domaine
    this.updateBoutons()
    this.dispatchFiltre(domaine)
  }

  updateBoutons() {
    if (this.domaineActif === null) {
      this.boutonTousTarget.classList.add("bg-ink", "text-white", "border-ink")
      this.boutonTousTarget.classList.remove("bg-white", "text-ink")
    } else {
      this.boutonTousTarget.classList.remove("bg-ink", "text-white", "border-ink")
      this.boutonTousTarget.classList.add("bg-white", "text-ink", "border-rule")
    }

    this.boutonTargets.forEach(bouton => {
      const domaine = bouton.dataset.domaine
      const couleur = bouton.dataset.couleur

      if (domaine === this.domaineActif) {
        bouton.style.backgroundColor = couleur
        bouton.style.borderColor = couleur
        bouton.style.color = "#ffffff"
      } else {
        bouton.style.backgroundColor = "#ffffff"
        bouton.style.borderColor = couleur + "40"
        bouton.style.color = ""
      }
    })
  }

  dispatchFiltre(domaine) {
    const event = new CustomEvent("filtre:change", {
      detail: { domaine: domaine },
      bubbles: true
    })
    this.element.dispatchEvent(event)
  }
}
