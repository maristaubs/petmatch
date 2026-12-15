import { Controller } from "@hotwired/stimulus"

// painel de filtros da lista de pets:
// a cada mudança, pergunta ao servidor quantos pets vão aparecer e escreve no botão.
// fechar o painel depois de mudar alguma coisa também salva, como o botão "Mostrar pets"
export default class extends Controller {
  static targets = ["total"]
  static values = { url: String }

  contar() {
    this.mudou = true
    const dados = new URLSearchParams(new FormData(this.element))
    fetch(`${this.urlValue}&${dados}`)
      .then((resposta) => resposta.text())
      .then((total) => {
        if (total === "0") {
          this.totalTarget.textContent = "Nenhum pet assim"
        } else if (total === "1") {
          this.totalTarget.textContent = "Mostrar 1 pet"
        } else {
          this.totalTarget.textContent = `Mostrar ${total} pets`
        }
      })
  }

  // o painel está fechando (X, Esc ou clique fora): se a pessoa mudou algo, salva
  aplicar() {
    if (!this.mudou) return

    this.mudou = false
    this.element.requestSubmit()
  }

  // desmarca tudo e volta a distância para 10 km
  limpar() {
    this.element.querySelectorAll('input[type="checkbox"]').forEach((caixa) => { caixa.checked = false })
    this.element.querySelector('input[value="10"]').checked = true
    this.contar()
  }
}
