import { Controller } from "@hotwired/stimulus"

// Fotos do pet: clicar numa miniatura mostra ela grande
export default class extends Controller {
  static targets = ["grande", "miniatura"]

  mostrar(event) {
    this.grandeTarget.src = event.params.foto
    this.miniaturaTargets.forEach((m) => m.classList.remove("ativa"))
    event.currentTarget.classList.add("ativa")
  }
}
