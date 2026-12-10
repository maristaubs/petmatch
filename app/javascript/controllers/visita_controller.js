import { Controller } from "@hotwired/stimulus"

// Escolher a visita: clicar num dia livre mostra os horários dele;
// clicar num horário preenche o campo escondido e libera o botão.
export default class extends Controller {
  static targets = ["dia", "horarios", "campo", "enviar"]

  connect() {
    // já começa no primeiro dia livre
    if (this.diaTargets.length) this.mostrar(this.diaTargets[0].dataset.dia)
  }

  escolherDia(event) {
    this.mostrar(event.currentTarget.dataset.dia)
  }

  escolherHora(event) {
    this.element.querySelectorAll(".chip").forEach((c) => c.classList.toggle("sel", c === event.currentTarget))
    this.campoTarget.value = event.params.valor
    this.enviarTarget.disabled = false
  }

  mostrar(dia) {
    this.diaTargets.forEach((d) => d.classList.toggle("sel", d.dataset.dia === dia))
    this.horariosTargets.forEach((h) => (h.hidden = h.dataset.dia !== dia))
    this.element.querySelectorAll(".chip").forEach((c) => c.classList.remove("sel"))
    this.campoTarget.value = ""
    this.enviarTarget.disabled = true
  }
}
