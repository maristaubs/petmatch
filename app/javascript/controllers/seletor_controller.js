import { Controller } from "@hotwired/stimulus"

// Seletor cachorro/gato da navbar da home: troca o bicho da hero e move o fundo amarelo
export default class extends Controller {
  static targets = ["botao", "fundo"]

  connect() {
    this.moverFundo(this.botaoTargets[0])
  }

  escolher(event) {
    const botao = event.currentTarget
    this.botaoTargets.forEach((b) => b.setAttribute("aria-pressed", "false"))
    botao.setAttribute("aria-pressed", "true")
    document.querySelector(".hero-pm").dataset.bicho = botao.dataset.bicho
    // guarda a escolha por 1 ano para o chat das outras telas mostrar o mesmo bicho
    document.cookie = `bicho=${botao.dataset.bicho}; path=/; max-age=31536000; SameSite=Lax`
    this.moverFundo(botao)
  }

  moverFundo(botao) {
    this.fundoTarget.style.width = `${botao.offsetWidth}px`
    this.fundoTarget.style.transform = `translateX(${botao.offsetLeft - this.fundoTarget.offsetLeft}px)`
  }
}
