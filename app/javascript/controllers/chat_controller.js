import { Controller } from "@hotwired/stimulus"

// Chat do canto da tela: abre e fecha a janela (o bicho sobe junto pelo CSS, com a classe chat-aberto).
// Ainda não tem quem responda: a pergunta aparece na conversa e o chat avisa que está aprendendo.
export default class extends Controller {
  static targets = ["botao", "mensagens", "pergunta"]

  alternar() {
    if (this.element.classList.contains("chat-aberto")) {
      this.fechar()
    } else {
      this.abrir()
    }
  }

  abrir() {
    this.element.classList.add("chat-aberto")
    this.botaoTarget.setAttribute("aria-expanded", "true")
    this.botaoTarget.setAttribute("aria-label", "Fechar o chat")
    this.perguntaTarget.focus()
  }

  fechar() {
    this.element.classList.remove("chat-aberto")
    this.botaoTarget.setAttribute("aria-expanded", "false")
    this.botaoTarget.setAttribute("aria-label", "Abrir o chat")
  }

  enviar(event) {
    event.preventDefault()
    const texto = this.perguntaTarget.value.trim()
    if (texto === "") return

    this.mensagem(texto, "chat-msg chat-msg-minha")
    this.mensagem("Ainda estou aprendendo a responder. Em breve vou poder te ajudar com isso!", "chat-msg")
    this.perguntaTarget.value = ""
  }

  // textContent (e não innerHTML) para o que a pessoa digitou aparecer só como texto
  mensagem(texto, classes) {
    const paragrafo = document.createElement("p")
    paragrafo.className = classes
    paragrafo.textContent = texto
    this.mensagensTarget.appendChild(paragrafo)
    this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
  }
}
