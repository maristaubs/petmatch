import { Controller } from "@hotwired/stimulus"

// Seletor adotar/doar da home: troca o texto e o botão da hero.
// Doar deixa a hero e a navbar no bege de quem cuida de pets.
export default class extends Controller {
  static targets = ["botao", "fundo"]

  connect() {
    if (this.hasBotaoTarget) this.moverFundo(this.botaoTargets[0])
  }

  escolher(event) {
    const botao = event.currentTarget
    this.botaoTargets.forEach((b) => b.setAttribute("aria-pressed", "false"))
    botao.setAttribute("aria-pressed", "true")
    this.element.dataset.lado = botao.dataset.lado
    document.body.classList.toggle("perfil-cuida", botao.dataset.lado === "doa")
    this.moverFundo(botao)
  }

  moverFundo(botao) {
    this.fundoTarget.style.width = `${botao.offsetWidth}px`
    this.fundoTarget.style.transform = `translateX(${botao.offsetLeft - this.fundoTarget.offsetLeft}px)`
  }
}
