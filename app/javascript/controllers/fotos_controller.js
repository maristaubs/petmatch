import { Controller } from "@hotwired/stimulus"

// Fotos escolhidas no formulário do pet: cria uma moldura para cada uma
export default class extends Controller {
  static targets = ["lista", "modelo"]

  escolher(event) {
    // tira as molduras das fotos novas escolhidas antes (as já salvas ficam)
    this.listaTarget.querySelectorAll(".moldura-nova").forEach((m) => m.remove())
    Array.from(event.target.files).forEach((arquivo) => {
      const moldura = this.modeloTarget.content.firstElementChild.cloneNode(true)
      moldura.classList.add("moldura-nova")
      moldura.querySelector("img").src = URL.createObjectURL(arquivo)
      this.listaTarget.appendChild(moldura)
    })
  }
}
