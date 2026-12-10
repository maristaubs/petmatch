import { Controller } from "@hotwired/stimulus"

// Sininho: abre e fecha a lista de avisos. Fecha ao clicar fora ou apertar Esc.
export default class extends Controller {
  static targets = ["botao", "lista"]

  connect() {
    this.fecharFora = (event) => { if (!this.element.contains(event.target)) this.fechar() }
    this.fecharEsc = (event) => { if (event.key === "Escape") this.fechar() }
    document.addEventListener("click", this.fecharFora)
    document.addEventListener("keydown", this.fecharEsc)
  }

  disconnect() {
    document.removeEventListener("click", this.fecharFora)
    document.removeEventListener("keydown", this.fecharEsc)
  }

  alternar() {
    this.listaTarget.hidden = !this.listaTarget.hidden
    this.botaoTarget.setAttribute("aria-expanded", !this.listaTarget.hidden)
  }

  fechar() {
    this.listaTarget.hidden = true
    this.botaoTarget.setAttribute("aria-expanded", false)
  }
}
