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
    const domainesPresents = new Set()
    data.projets.forEach((projet, index) => {
      const color = COULEURS_DOMAINES[projet.domaine] || "#737373"
      domainesPresents.add(projet.domaine)
      const delay = ((index * 0.27) % 3).toFixed(2)
      const icon = L.divIcon({
        html: `<div class="leaflet-marker-pulse" style="width:14px;height:14px;border-radius:50%;background:${color};border:2px solid #ffffff;box-shadow:0 0 0 1px rgba(0,0,0,0.15),0 2px 4px rgba(0,0,0,0.2);animation-delay:${delay}s;"></div>`,
        className: "",
        iconSize: [14, 14],
        iconAnchor: [7, 7]
      })
      const marker = L.marker([projet.latitude, projet.longitude], { icon: icon })
      marker.bindPopup(this.popupHtml(projet, color), { maxWidth: 300 })
      this.cluster.addLayer(marker)
      this.markers.push({ marker, projet })
    })

    this.addLegend(Array.from(domainesPresents).sort())
  }

  addLegend(domaines) {
    const L = window.L
    const legend = L.control({ position: "bottomleft" })

    legend.onAdd = () => {
      const div = L.DomUtil.create("div", "carte-legend")
      div.style.cssText = "background:#ffffff;padding:10px 12px;border-radius:6px;box-shadow:0 1px 3px rgba(0,0,0,0.15);font-family:inherit;font-size:12px;line-height:1.5;max-width:220px;"

      const items = domaines.map((d) => {
        const color = COULEURS_DOMAINES[d] || "#737373"
        return `<div style="display:flex;align-items:center;gap:8px;margin:2px 0;">
          <span style="display:inline-block;width:12px;height:12px;border-radius:50%;background:${color};border:2px solid #fff;box-shadow:0 0 0 1px rgba(0,0,0,0.1);flex-shrink:0;"></span>
          <span style="color:#1c1917;">${escapeHtml(d)}</span>
        </div>`
      }).join("")

      div.innerHTML = `
        <div style="font-weight:700;color:#1c1917;margin-bottom:6px;font-size:11px;text-transform:uppercase;letter-spacing:0.05em;">Domaines</div>
        ${items}
      `

      L.DomEvent.disableClickPropagation(div)
      L.DomEvent.disableScrollPropagation(div)
      return div
    }

    legend.addTo(this.map)
    this.legend = legend
  }

  popupHtml(projet, color) {
    const impact = projet.impact_chiffre
      ? `<p style="margin:6px 0 0;font-size:12px;color:#57534e;"><strong>Impact :</strong> ${escapeHtml(projet.impact_chiffre)}</p>`
      : ""

    return `
      <div style="font-family:inherit;min-width:220px;">
        <div style="display:inline-block;padding:2px 8px;border-radius:4px;color:#fff;font-size:10px;font-weight:600;letter-spacing:0.05em;text-transform:uppercase;background-color:${color};">
          ${escapeHtml(projet.domaine || "")}
        </div>
        <h3 style="margin:8px 0 2px;font-size:15px;font-weight:700;color:#1c1917;line-height:1.3;">${escapeHtml(projet.titre)}</h3>
        <p style="margin:0;font-size:12px;color:#78716c;">${escapeHtml(projet.collectivite)}</p>
        ${impact}
        <a href="${projet.url_fiche}" style="display:inline-block;margin-top:10px;color:#ea580c;font-size:13px;font-weight:600;text-decoration:none;">Voir la fiche →</a>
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
