import { Controller } from "@hotwired/stimulus"

// Chat do canto da tela: abre e fecha a janela (o bicho sobe junto pelo CSS, com a classe chat-aberto)
// e manda a pergunta para o AssistenteController, que responde com a IA.
export default class extends Controller {
  static targets = ["botao", "mensagens", "pergunta"]
  static values = { url: String, pet: String }

  connect() {
    // a conversa até aqui, para a IA lembrar do que já foi falado
    this.historico = []
    this.conferirRodape()
  }

  // em cima do rodapé preto, o recado do botão fica branco
  conferirRodape() {
    const rodape = document.querySelector(".rodape")
    if (!rodape) return

    const botao = this.botaoTarget.getBoundingClientRect()
    const sobreORodape = rodape.getBoundingClientRect().top < botao.top + botao.height / 2
    this.element.classList.toggle("chat-sobre-rodape", sobreORodape)
  }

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

  // botão de pergunta pronta: escreve a pergunta no campo e envia, como se a pessoa tivesse digitado
  sugerir(event) {
    if (this.esperando) return

    this.perguntaTarget.value = event.currentTarget.textContent.trim()
    this.perguntaTarget.form.requestSubmit()
  }

  async enviar(event) {
    event.preventDefault()
    const texto = this.perguntaTarget.value.trim()
    if (texto === "" || this.esperando) return

    this.mensagem(texto, "chat-msg chat-msg-minha")
    this.perguntaTarget.value = ""
    this.esperando = true
    const resposta = this.mensagem("Digitando…", "chat-msg chat-msg-digitando")

    try {
      const pedido = await fetch(this.urlValue, {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content
        },
        body: JSON.stringify({ pergunta: texto, historico: this.historico, pet_id: this.petValue })
      })
      const dados = await pedido.json()
      resposta.textContent = dados.resposta
      this.historico.push({ papel: "pessoa", texto: texto }, { papel: "assistente", texto: dados.resposta })
    } catch {
      resposta.textContent = "Não consegui responder agora. Tente de novo daqui a pouco."
    }
    resposta.classList.remove("chat-msg-digitando")
    this.esperando = false
    this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
  }

  // textContent (e não innerHTML) para o que a pessoa digitou aparecer só como texto
  mensagem(texto, classes) {
    const paragrafo = document.createElement("p")
    paragrafo.className = classes
    paragrafo.textContent = texto
    this.mensagensTarget.appendChild(paragrafo)
    this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
    return paragrafo
  }
}
