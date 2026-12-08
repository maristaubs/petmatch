import { Controller } from "@hotwired/stimulus"

// Mostra uma pergunta por vez. Clicar numa opção ou apertar Enter vai para a próxima;
// na última, envia o formulário.
export default class extends Controller {
  static targets = ["passo", "progresso", "voltar"]

  connect() {
    // se o Rails voltou com erro, começa na pergunta que deu erro
    const comErro = this.passoTargets.findIndex((passo) => passo.querySelector(".is-invalid"))
    this.mostrar(comErro >= 0 ? comErro : 0)
  }

  avancar() {
    const campo = this.campoDeTexto(this.passoTargets[this.atual])
    if (campo && !campo.reportValidity()) return

    if (this.atual === this.passoTargets.length - 1) {
      this.element.requestSubmit()
    } else {
      this.mostrar(this.atual + 1)
    }
  }

  // opção clicada: espera um pouquinho para a pessoa ver o que escolheu
  // "Não tenho": desmarca as caixas da pergunta e avança
  nenhum() {
    this.passoTargets[this.atual].querySelectorAll("input[type=checkbox]").forEach((caixa) => { caixa.checked = false })
    this.avancar()
  }

  escolher() {
    setTimeout(() => this.avancar(), 350)
  }

  enter(event) {
    if (event.target.tagName === "TEXTAREA") return
    event.preventDefault()
    this.avancar()
  }

  voltar(event) {
    event.preventDefault()
    if (this.atual > 0) this.mostrar(this.atual - 1)
  }

  mostrar(indice) {
    this.atual = indice
    this.passoTargets.forEach((passo, i) => passo.classList.toggle("ativa", i === indice))
    this.progressoTarget.style.width = `${((indice + 1) / this.passoTargets.length) * 100}%`
    this.voltarTarget.classList.toggle("invisible", indice === 0)
    const campo = this.campoDeTexto(this.passoTargets[indice])
    if (campo) campo.focus()
  }

  campoDeTexto(passo) {
    return passo.querySelector("input[type=text], input[type=email], input[type=password], input[type=number], textarea")
  }
}
