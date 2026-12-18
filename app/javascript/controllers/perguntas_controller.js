import { Controller } from "@hotwired/stimulus"

// Mostra uma pergunta por vez. Clicar numa opção ou apertar Enter vai para a próxima;
// na última, envia o formulário.
export default class extends Controller {
  static targets = ["passo", "progresso", "voltar", "erro", "falha"]

  connect() {
    this.element.addEventListener("turbo:submit-end", (event) => {
      if (event.detail.error) this.avisarFalha("a conexão caiu")
    })
    // se o Rails voltou com erro, começa na pergunta que deu erro
    const comErro = this.passoTargets.findIndex((passo) => passo.querySelector(".is-invalid"))
    // a primeira pergunta pode não valer para esta pessoa (ex.: "é de uma ONG?" para quem adota)
    this.primeiro = 0
    while (this.primeiro < this.passoTargets.length - 1 && this.pular(this.passoTargets[this.primeiro])) this.primeiro++
    this.mostrar(comErro >= 0 ? comErro : this.primeiro)
  }

  avancar() {
    const campo = this.campoDeTexto(this.passoTargets[this.atual])
    if (campo && !campo.reportValidity()) return

    let proximo = this.atual + 1
    while (proximo < this.passoTargets.length && this.pular(this.passoTargets[proximo])) proximo++

    if (proximo === this.passoTargets.length) {
      // envia uma vez só: clicar de novo enquanto carrega criava o mesmo endereço duas vezes
      if (this.enviando) return
      this.enviando = true
      this.erroTarget.hidden = true
      this.element.requestSubmit()
      // internet ruim pode não dar erro nem resposta: depois de 15 segundos, avisa
      this.demora = setTimeout(() => this.avisarFalha("sem resposta em 15 segundos"), 15000)
    } else {
      this.mostrar(proximo)
    }
  }

  // o envio falhou: mostra o aviso embaixo da pergunta e deixa enviar de novo
  avisarFalha(motivo) {
    clearTimeout(this.demora)
    this.enviando = false
    this.falhaTarget.disabled = false
    this.falhaTarget.value = motivo
    this.passoTargets[this.atual].append(this.erroTarget)
    this.erroTarget.hidden = false
  }

  disconnect() {
    clearTimeout(this.demora)
    clearTimeout(this.espera)
  }

  // pergunta que não vale para o que a pessoa já respondeu (ex.: porte para quem quer gato):
  // marca o "tanto faz" dela e diz que é para pular.
  // data-pular-se="id": pula se a opção estiver marcada; data-mostrar-se="id": só mostra se estiver marcada
  pular(passo) {
    const id = passo.dataset.pularSe
    const mostrarSe = passo.dataset.mostrarSe
    let pula = false
    if (id && document.getElementById(id)?.checked) pula = true
    if (mostrarSe && !document.getElementById(mostrarSe)?.checked) pula = true
    // campo de texto de pergunta pulada não vai junto no formulário
    const campo = this.campoDeTexto(passo)
    if (campo) campo.disabled = pula
    if (!pula) return false
    const tantoFaz = passo.querySelector('.opcao-tanto-faz input')
    if (tantoFaz) tantoFaz.checked = true
    return true
  }

  // "Não tenho": desmarca as caixas da pergunta e avança
  nenhum() {
    this.passoTargets[this.atual].querySelectorAll("input[type=checkbox]").forEach((caixa) => { caixa.checked = false })
    this.avancar()
  }

  // opção clicada: espera um pouquinho para a pessoa ver o que escolheu
  escolher(event) {
    // "O que te traz aqui?": as cores mudam na hora para o perfil escolhido
    if (event.target.name === "quem") document.body.classList.toggle("perfil-cuida", event.target.value === "doar")
    // trocou de opção bem rápido: só o último clique conta
    clearTimeout(this.espera)
    this.espera = setTimeout(() => this.avancar(), 350)
  }

  enter(event) {
    if (event.target.tagName === "TEXTAREA") return
    event.preventDefault()
    this.avancar()
  }

  voltar(event) {
    event.preventDefault()
    let anterior = this.atual - 1
    while (anterior >= 0 && this.pular(this.passoTargets[anterior])) anterior--
    if (anterior >= 0) this.mostrar(anterior)
  }

  mostrar(indice) {
    clearTimeout(this.espera)
    this.erroTarget.hidden = true
    this.atual = indice
    this.passoTargets.forEach((passo, i) => passo.classList.toggle("ativa", i === indice))
    this.progressoTarget.style.width = `${((indice + 1) / this.passoTargets.length) * 100}%`
    this.voltarTarget.classList.toggle("invisible", indice <= this.primeiro)
    const campo = this.campoDeTexto(this.passoTargets[indice])
    if (campo) campo.focus()
  }

  campoDeTexto(passo) {
    return passo.querySelector("input[type=text], input[type=email], input[type=password], input[type=number], textarea")
  }
}
