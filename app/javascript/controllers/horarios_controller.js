import { Controller } from "@hotwired/stimulus"

// Horário de visita: com a chave "mesmo horário" ligada, mostra os dias em bolinhas e um horário só;
// desligada, mostra um dia por linha, cada um com o seu horário
export default class extends Controller {
  static targets = ["chave", "mesmo", "lista", "letra", "das", "ate", "dia"]

  connect() {
    this.mostrar()
    this.diaTargets.forEach((dia) => this.atualizarDia(dia))
  }

  trocar() {
    // ao desligar, a lista começa com o que estava marcado em cima
    if (!this.chaveTarget.checked) {
      this.diaTargets.forEach((dia) => {
        const letra = this.letraTargets.find((l) => l.value === dia.dataset.dia)
        dia.querySelector("input[type=checkbox]").checked = letra.checked
        const [das, ate] = dia.querySelectorAll("select")
        das.value = this.dasTarget.value
        ate.value = this.ateTarget.value
        this.atualizarDia(dia)
      })
    }
    this.mostrar()
  }

  mostrarDia(event) {
    this.atualizarDia(event.target.closest(".horarios-dia"))
  }

  mostrar() {
    const mesmo = this.chaveTarget.checked
    this.mesmoTarget.hidden = !mesmo
    this.listaTarget.hidden = mesmo
  }

  atualizarDia(dia) {
    dia.classList.toggle("ligado", dia.querySelector("input[type=checkbox]").checked)
  }
}
