import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["map"]
  static values = {
    latitude: Number,
    longitude: Number,
    couleur: String,
    titre: String
  }

  async connect() {
    if (typeof window.L === "undefined") {
      await this.chargerLeaflet()
    }
    this.initCarte()
  }

  chargerLeaflet() {
    return new Promise((resolve) => {
      const link = document.createElement("link")
      link.rel = "stylesheet"
      link.href = "https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"
      document.head.appendChild(link)

      const script = document.createElement("script")
      script.src = "https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
      script.onload = resolve
      document.head.appendChild(script)
    })
  }

  initCarte() {
    const lat = this.latitudeValue
    const lng = this.longitudeValue
    const couleur = this.couleurValue
    const titre = this.titreValue

    this.map = window.L.map(this.mapTarget, {
      center: [lat, lng],
      zoom: 8,
      zoomControl: true,
      scrollWheelZoom: false,
      dragging: true
    })

    window.L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: '© OpenStreetMap',
      maxZoom: 18
    }).addTo(this.map)

    const icon = window.L.divIcon({
      className: "commun-mini-marker-wrapper",
      html: `<div style="
        width: 28px;
        height: 28px;
        border-radius: 50%;
        background-color: ${couleur};
        border: 3px solid #1A1410;
        box-shadow: 3px 3px 0 #1A1410;
      "></div>`,
      iconSize: [28, 28],
      iconAnchor: [14, 14]
    })

    window.L.marker([lat, lng], { icon: icon }).addTo(this.map)
      .bindTooltip(titre, {
        permanent: false,
        direction: "top",
        offset: [0, -10]
      })
  }
}
