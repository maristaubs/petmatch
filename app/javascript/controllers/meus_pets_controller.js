import { Controller } from "@hotwired/stimulus"

// abas e busca de Meus pets: mostra só os pets da aba escolhida que têm o texto digitado no nome
export default class extends Controller {
  static targets = ["aba", "campo", "pet", "vazio"]

  connect() {
    this.aba = "todos"
  }

  escolher(event) {
    this.aba = event.currentTarget.dataset.aba
    this.abaTargets.forEach((aba) => aba.classList.toggle("ativa", aba === event.currentTarget))
    this.filtrar()
  }

  filtrar() {
    const digitado = this.campoTarget.value.trim()
    const termo = this.semAcento(digitado)

    this.petTargets.forEach((pet) => {
      const naAba = this.aba === "todos" || pet.dataset.aba === this.aba
      const noNome = this.semAcento(pet.dataset.nome).includes(termo)
      pet.hidden = !(naAba && noNome)
    })

    this.vazioTarget.hidden = this.petTargets.some((pet) => !pet.hidden)
    this.vazioTarget.textContent = digitado ? `Nenhum pet com “${digitado}” no nome.` : "Nenhum pet aqui por enquanto."
  }

  // "Marília" e "marilia" acham o mesmo pet
  semAcento(texto) {
    return texto.normalize("NFD").replace(/[̀-ͯ]/g, "").toLowerCase()
  }
}
