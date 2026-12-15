import { Controller } from "@hotwired/stimulus"

// Aviso do canto (login, logout, erros): some sozinho depois de 5 segundos
export default class extends Controller {
  connect() {
    this.timer = setTimeout(() => this.element.querySelector(".btn-close").click(), 5000)
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
