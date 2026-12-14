import { Controller } from "@hotwired/stimulus"
import * as maplibregl from "maplibre-gl"

// Mapa com as cores do site. Com o target "pino", marca o endereço com ele (mapa da visita);
// com o valor "raio", desenha um círculo em volta do centro (região aproximada, na página do pet).
// Usa o MapLibre com os mapas gratuitos do OpenFreeMap, sem chave.
const CORES = {
  fundo: "#FBF3DC",
  agua: "#BFD9D6",
  verde: "#E3E8C4",
  predio: "#F7EDD2",
  borda: "#EADFC2",
  rua: "#FFFFFF",
  avenida: "#F7D145",
  texto: "#5F5A52"
}

export default class extends Controller {
  static values = { latitude: Number, longitude: Number, raio: Number }
  static targets = ["pino"]

  connect() {
    const centro = [this.longitudeValue, this.latitudeValue]
    this.mapa = new maplibregl.Map({
      container: this.element,
      style: "https://tiles.openfreemap.org/styles/positron",
      center: centro,
      // com o círculo, mais afastado para mostrar a região em volta; no celular, mais ainda
      zoom: this.raioValue ? (window.innerWidth < 600 ? 12.6 : 13.4) : 14.6,
      scrollZoom: false,
      attributionControl: { compact: true }
    })
    this.mapa.addControl(new maplibregl.NavigationControl({ showCompass: false }), "top-right")
    this.mapa.on("style.load", () => {
      this.pintar()
      if (this.raioValue) this.desenharCirculo()
    })

    if (this.hasPinoTarget) {
      const pino = this.pinoTarget.content.firstElementChild.cloneNode(true)
      new maplibregl.Marker({ element: pino, anchor: "bottom" }).setLngLat(centro).addTo(this.mapa)
    }
  }

  disconnect() {
    this.mapa.remove()
  }

  // círculo amarelo com borda caramelo, de "raio" metros, em volta do centro
  desenharCirculo() {
    const pontos = []
    for (let i = 0; i <= 64; i++) {
      const angulo = (i / 64) * 2 * Math.PI
      const lng = this.longitudeValue + (this.raioValue / (111320 * Math.cos((this.latitudeValue * Math.PI) / 180))) * Math.cos(angulo)
      const lat = this.latitudeValue + (this.raioValue / 110540) * Math.sin(angulo)
      pontos.push([lng, lat])
    }
    this.mapa.addSource("regiao", { type: "geojson", data: { type: "Feature", geometry: { type: "Polygon", coordinates: [pontos] } } })
    this.mapa.addLayer({ id: "regiao", type: "fill", source: "regiao", paint: { "fill-color": CORES.avenida, "fill-opacity": 0.35 } })
    this.mapa.addLayer({ id: "regiao-borda", type: "line", source: "regiao", paint: { "line-color": "#C46A21", "line-width": 2.5 } })
  }

  // troca as cores de cada camada do mapa pelas do site
  pintar() {
    this.mapa.getStyle().layers.forEach((camada) => {
      const id = camada.id
      if (camada.type === "background") {
        this.mapa.setPaintProperty(id, "background-color", CORES.fundo)
      } else if (camada.type === "fill") {
        let cor = CORES.fundo
        if (/water/.test(id)) cor = CORES.agua
        else if (/park|wood|grass|landcover|landuse/.test(id)) cor = CORES.verde
        else if (/building/.test(id)) cor = CORES.predio
        this.mapa.setPaintProperty(id, "fill-color", cor)
        if (/building/.test(id)) this.mapa.setPaintProperty(id, "fill-outline-color", CORES.borda)
      } else if (camada.type === "line") {
        if (/boundary|admin/.test(id)) this.mapa.setLayoutProperty(id, "visibility", "none")
        else if (/water|river/.test(id)) this.mapa.setPaintProperty(id, "line-color", CORES.agua)
        else if (/casing/.test(id)) this.mapa.setPaintProperty(id, "line-color", CORES.borda)
        else if (/motorway|trunk|primary/.test(id)) this.mapa.setPaintProperty(id, "line-color", CORES.avenida)
        else this.mapa.setPaintProperty(id, "line-color", CORES.rua)
      } else if (camada.type === "symbol") {
        if (/poi/.test(id)) this.mapa.setLayoutProperty(id, "visibility", "none")
        this.mapa.setPaintProperty(id, "text-color", CORES.texto)
        this.mapa.setPaintProperty(id, "text-halo-color", CORES.fundo)
      }
    })
  }
}
