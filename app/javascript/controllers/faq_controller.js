import { Controller } from "@hotwired/stimulus"

// busca das perguntas frequentes: esconde as perguntas que não têm a palavra digitada
export default class extends Controller {
  static targets = ["campo", "grupo", "item", "vazio"]

  buscar() {
    const termo = this.campoTarget.value.trim().toLowerCase()

    this.itemTargets.forEach((item) => {
      const achou = item.textContent.toLowerCase().includes(termo)
      item.hidden = !achou
      // com uma palavra inteira digitada, a resposta já aparece aberta
      item.open = achou && termo.length > 2
    })

    this.grupoTargets.forEach((grupo) => {
      grupo.hidden = !grupo.querySelector(".faq-item:not([hidden])")
    })

    this.vazioTarget.hidden = this.itemTargets.some((item) => !item.hidden)
  }
}
