import { Controller } from "@hotwired/stimulus"

// Fotos do formulário do pet: cada uma ganha uma moldura para enquadrar.
// Escolher de novo soma às que já estavam; o × tira só aquela foto.
export default class extends Controller {
  static targets = ["lista", "modelo", "campo", "remover"]

  connect() {
    // lista com as fotos novas; o campo de arquivo é atualizado a partir dela
    this.escolhidas = new DataTransfer()
  }

  escolher(event) {
    Array.from(event.target.files).forEach((arquivo) => {
      this.escolhidas.items.add(arquivo)
      const moldura = this.modeloTarget.content.firstElementChild.cloneNode(true)
      moldura.classList.add("moldura-nova")
      moldura.arquivo = arquivo
      moldura.querySelector("img").src = URL.createObjectURL(arquivo)
      this.listaTarget.appendChild(moldura)
    })
    this.campoTarget.files = this.escolhidas.files
    this.avisar()
  }

  tirar(event) {
    const moldura = event.target.closest(".moldura")
    if (moldura.arquivo) {
      // foto nova: sai da lista que vai ser enviada
      const fica = new DataTransfer()
      Array.from(this.escolhidas.files).forEach((a) => { if (a !== moldura.arquivo) fica.items.add(a) })
      this.escolhidas = fica
      this.campoTarget.files = this.escolhidas.files
      moldura.remove()
    } else {
      // foto já salva: marca para apagar quando salvar
      moldura.querySelector("[data-fotos-target=remover]").checked = true
      moldura.hidden = true
    }
    this.avisar()
  }

  // o card da revisão usa a primeira foto
  avisar() {
    this.element.dispatchEvent(new Event("change", { bubbles: true }))
  }
}
