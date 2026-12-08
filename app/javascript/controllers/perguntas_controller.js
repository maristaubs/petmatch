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

    let proximo = this.atual + 1
    while (proximo < this.passoTargets.length && this.pular(this.passoTargets[proximo])) proximo++

    if (proximo === this.passoTargets.length) {
      this.element.requestSubmit()
    } else {
      this.mostrar(proximo)
    }
  }

  // pergunta que não vale para o que a pessoa já respondeu (ex.: porte para quem quer gato):
  // marca o "tanto faz" dela e diz que é para pular
  pular(passo) {
    const id = passo.dataset.pularSe
    if (!id || !document.getElementById(id)?.checked) return false
    const tantoFaz = passo.querySelector('input[value="tanto faz"]')
    if (tantoFaz) tantoFaz.checked = true
    return true
  }

  // "Não tenho": desmarca as caixas da pergunta e avança
  nenhum() {
    this.passoTargets[this.atual].querySelectorAll("input[type=checkbox]").forEach((caixa) => { caixa.checked = false })
    this.avancar()
  }

  // opção clicada: espera um pouquinho para a pessoa ver o que escolheu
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
    let anterior = this.atual - 1
    while (anterior > 0 && this.pular(this.passoTargets[anterior])) anterior--
    if (anterior >= 0) this.mostrar(anterior)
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
