import { Controller } from "@hotwired/stimulus"

// Enquadrar uma foto: arrastar move, zoom aproxima.
// Guarda o pedaço visível em fração da foto: "x,y,largura,altura"
export default class extends Controller {
  static targets = ["janela", "foto", "zoom", "recorte"]

  connect() {
    if (this.fotoTarget.complete && this.fotoTarget.naturalWidth) this.carregou()
    // dentro de uma parte escondida a moldura não tem tamanho: mede de novo quando ela aparece
    this.medir = () => { if (this.fotoTarget.naturalWidth && this.janelaTarget.clientWidth) this.carregou() }
    window.addEventListener("etapa-mostrada", this.medir)
  }

  disconnect() {
    window.removeEventListener("etapa-mostrada", this.medir)
  }

  carregou() {
    const foto = this.fotoTarget
    const janela = this.janelaTarget
    if (!janela.clientWidth) return
    // proporção da foto dividida pela da moldura
    this.proporcao = (foto.naturalWidth / foto.naturalHeight) / (janela.clientWidth / janela.clientHeight)

    const salvo = this.recorteTarget.value.split(",").map(Number)
    if (salvo.length === 4 && salvo.every((n) => !isNaN(n))) {
      const [x, y, w] = salvo
      this.zoomTarget.value = this.larguraBase() / w
      this.centroX = x + w / 2
      this.centroY = y + salvo[3] / 2
    } else {
      this.centroX = 0.5
      this.centroY = 0.5
    }
    this.desenhar()
  }

  // com zoom 1, a foto cobre a moldura inteira
  larguraBase() { return this.proporcao > 1 ? 1 / this.proporcao : 1 }
  alturaBase() { return this.proporcao > 1 ? 1 : this.proporcao }

  desenhar() {
    const zoom = Number(this.zoomTarget.value)
    const w = this.larguraBase() / zoom
    const h = this.alturaBase() / zoom
    // não deixa sair da foto
    this.centroX = Math.min(Math.max(this.centroX, w / 2), 1 - w / 2)
    this.centroY = Math.min(Math.max(this.centroY, h / 2), 1 - h / 2)
    const x = this.centroX - w / 2
    const y = this.centroY - h / 2

    const largura = this.janelaTarget.clientWidth / w
    const altura = this.janelaTarget.clientHeight / h
    Object.assign(this.fotoTarget.style, {
      width: `${largura}px`,
      height: `${altura}px`,
      left: `${-x * largura}px`,
      top: `${-y * altura}px`
    })
    // só guarda se a pessoa mexeu; sem mexer, o site enquadra sozinho
    if (this.mexeu) this.recorteTarget.value = [x, y, w, h].map((n) => n.toFixed(4)).join(",")
  }

  zoom() {
    this.mexeu = true; this.element.classList.add("mexida")
    if (this.proporcao) this.desenhar()
  }

  // roda do mouse ou dois dedos no trackpad também dão zoom
  rolar(event) {
    event.preventDefault()
    this.zoomTarget.value = Number(this.zoomTarget.value) - event.deltaY * 0.005
    this.zoom()
  }

  pegar(event) {
    if (!this.proporcao) return
    event.preventDefault()
    const inicio = { x: event.clientX, y: event.clientY, cx: this.centroX, cy: this.centroY }
    const mover = (e) => {
      this.centroX = inicio.cx - (e.clientX - inicio.x) / this.fotoTarget.offsetWidth
      this.centroY = inicio.cy - (e.clientY - inicio.y) / this.fotoTarget.offsetHeight
      this.mexeu = true; this.element.classList.add("mexida")
      this.desenhar()
    }
    const soltar = () => {
      window.removeEventListener("pointermove", mover)
      window.removeEventListener("pointerup", soltar)
      this.janelaTarget.classList.remove("arrastando")
    }
    this.janelaTarget.classList.add("arrastando")
    window.addEventListener("pointermove", mover)
    window.addEventListener("pointerup", soltar)
  }
}
