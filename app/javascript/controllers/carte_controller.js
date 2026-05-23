import { Controller } from "@hotwired/stimulus"

const COULEURS_DOMAINES = {
  "Eau":                   "#0ea5e9",
  "Déchets":               "#65a30d",
  "Voirie":                "#78716c",
  "Énergie":               "#eab308",
  "Mobilité":              "#2563eb",
  "Sécurité/Risques":      "#dc2626",
  "Environnement":         "#16a34a",
  "Restauration scolaire": "#f97316",
  "Relation usagers":      "#9333ea",
  "RH/Administration":     "#7c3aed",
  "Finances":              "#059669",
  "Urbanisme":             "#a16207",
  "Acculturation interne": "#db2777",
  "Formation":             "#0d9488",
  "Stratégie globale":     "#4f46e5",
  "Gouvernance":           "#475569",
  "Multiple":              "#737373"
}

const LEAFLET_JS_URL = "https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"
const MARKERCLUSTER_JS_URL = "https://unpkg.com/leaflet.markercluster@1.5.3/dist/leaflet.markercluster.js"

function loadScript(src) {
  return new Promise((resolve, reject) => {
    const existing = document.querySelector(`script[src="${src}"]`)
    if (existing) {
      if (existing.dataset.loaded === "true") {
        resolve()
      } else {
        existing.addEventListener("load", () => resolve())
        existing.addEventListener("error", () => reject(new Error(`Failed to load ${src}`)))
      }
      return
    }
    const script = document.createElement("script")
    script.src = src
    script.crossOrigin = ""
    script.async = false
    script.onload = () => { script.dataset.loaded = "true"; resolve() }
    script.onerror = () => reject(new Error(`Failed to load ${src}`))
    document.head.appendChild(script)
  })
}

export default class extends Controller {
  static targets = ["map"]
  static values = { apiUrl: String }

  async connect() {
    try {
      if (!window.L) {
        await loadScript(LEAFLET_JS_URL)
      }
      if (!window.L.markerClusterGroup) {
        await loadScript(MARKERCLUSTER_JS_URL)
      }
      this.markers = []
      this.initMap()
      await this.loadMarkers()
      this.filtreHandler = (event) => this.filterByDomaine(event.detail.domaine)
      document.addEventListener("filtre:change", this.filtreHandler)
    } catch (err) {
      console.error("[carte] échec d'initialisation :", err)
    }
  }

  disconnect() {
    if (this.filtreHandler) {
      document.removeEventListener("filtre:change", this.filtreHandler)
    }
    if (this.map) {
      this.map.remove()
      this.map = null
    }
  }

  filterByDomaine(domaine) {
    if (!this.cluster) return
    this.markers.forEach(({ marker, projet }) => {
      const correspond = !domaine || projet.domaine === domaine
      if (correspond) {
        if (!this.cluster.hasLayer(marker)) {
          this.cluster.addLayer(marker)
        }
      } else {
        if (this.cluster.hasLayer(marker)) {
          this.cluster.removeLayer(marker)
        }
      }
    })
  }

  initMap() {
    const L = window.L
    this.map = L.map(this.mapTarget, {
      center: [46.8, 2.3],
      zoom: 5.5,
      zoomSnap: 0.5,
      scrollWheelZoom: true
    })

    L.tileLayer("https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
      attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
      maxZoom: 19
    }).addTo(this.map)

    this.cluster = L.markerClusterGroup({ maxClusterRadius: 50 })
    this.map.addLayer(this.cluster)
  }

  async loadMarkers() {
    const response = await fetch(this.apiUrlValue, { headers: { "Accept": "application/json" } })
    if (!response.ok) throw new Error(`API ${response.status}`)
    const data = await response.json()

    const L = window.L
    data.projets.forEach((projet, index) => {
      const color = COULEURS_DOMAINES[projet.domaine] || "#6B7280"
      const icon = L.divIcon({
        className: 'commun-marker-wrapper',
        html: `<div class="commun-marker" style="background-color: ${color};"></div>`,
        iconSize: [22, 22],
        iconAnchor: [11, 11],
        popupAnchor: [0, -11]
      })
      const marker = L.marker([projet.latitude, projet.longitude], { icon: icon })
      marker.bindPopup(this.popupHtml(projet, color), { maxWidth: 300 })
      this.cluster.addLayer(marker)
      this.markers.push({ marker, projet })
    })
  }

  popupHtml(projet, color) {
    const impact = projet.impact_chiffre
      ? `<p style="margin:8px 0 0;font-size:13px;color:#1A1410;font-family:'DM Sans',sans-serif;"><strong>Impact :</strong> ${escapeHtml(projet.impact_chiffre)}</p>`
      : ""

    return `
      <div style="font-family:'DM Sans',sans-serif;min-width:220px;color:#1A1410;">
        <div style="display:inline-block;padding:4px 10px;color:#1A1410;font-size:11px;font-weight:800;letter-spacing:0.05em;text-transform:uppercase;background-color:${color};border:1.5px solid #1A1410;">
          ${escapeHtml(projet.domaine || "")}
        </div>
        <h3 style="margin:10px 0 2px;font-family:'Archivo',sans-serif;font-size:16px;font-weight:800;color:#1A1410;line-height:1.2;text-transform:uppercase;letter-spacing:-0.01em;">${escapeHtml(projet.titre)}</h3>
        <p style="margin:0;font-size:13px;color:#6B5C50;font-weight:500;">${escapeHtml(projet.collectivite)}</p>
        ${impact}
        <a href="${projet.url_fiche}" style="display:inline-block;margin-top:12px;color:#FF5722;font-size:13px;font-weight:800;text-decoration:none;text-transform:uppercase;letter-spacing:0.05em;">VOIR LA FICHE →</a>
      </div>
    `
  }
}

function escapeHtml(str) {
  if (str == null) return ""
  return String(str)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#039;")
}
