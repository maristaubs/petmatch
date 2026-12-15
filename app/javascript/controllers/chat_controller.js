import { Controller } from "@hotwired/stimulus"

// Chat do canto da tela: abre e fecha a janela (o bicho sobe junto pelo CSS, com a classe chat-aberto)
// e manda a pergunta para o AssistenteController, que responde com a IA e guarda a conversa.
// Aba "Anteriores": lista as conversas da pessoa; clicar numa abre ela para continuar.
export default class extends Controller {
  static targets = ["botao", "mensagens", "pergunta", "opcoes", "formulario", "abaConversa", "abaAnteriores", "anteriores", "lista"]
  static values = { url: String, pet: String, conversasUrl: String, conversa: String }

  connect() {
    this.conferirRodape()
    this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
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
    this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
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
        body: JSON.stringify({ pergunta: texto, conversation_id: this.conversaValue, pet_id: this.petValue })
      })
      const dados = await pedido.json()
      resposta.textContent = dados.resposta
      if (dados.conversation_id) this.conversaValue = dados.conversation_id
    } catch {
      resposta.textContent = "Não consegui responder agora. Tente de novo daqui a pouco."
    }
    resposta.classList.remove("chat-msg-digitando")
    this.esperando = false
    this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
  }

  // aba "Conversa"
  mostrarConversa() {
    this.escolherAba(false)
  }

  // aba "Anteriores": pede a lista ao servidor e mostra a data e a primeira pergunta de cada conversa
  async mostrarAnteriores() {
    this.escolherAba(true)
    this.listaTarget.textContent = "Carregando…"
    const conversas = await (await fetch(this.conversasUrlValue, { headers: { "Accept": "application/json" } })).json()
    this.listaTarget.textContent = conversas.length === 0 ? "Suas conversas vão aparecer aqui." : ""
    conversas.forEach((conversa) => {
      const item = document.createElement("button")
      item.type = "button"
      item.className = "chat-conversa"
      if (String(conversa.id) === String(this.conversaValue)) item.classList.add("atual")
      const quando = document.createElement("small")
      quando.textContent = conversa.quando
      const titulo = document.createElement("span")
      titulo.textContent = conversa.titulo
      item.append(quando, titulo)
      item.addEventListener("click", () => this.abrirConversa(conversa.id))
      this.listaTarget.appendChild(item)
    })
  }

  // abre uma conversa antiga para ler e continuar
  async abrirConversa(id) {
    const mensagens = await (await fetch(`${this.conversasUrlValue}/${id}`, { headers: { "Accept": "application/json" } })).json()
    this.limparConversa()
    mensagens.forEach((mensagem) => {
      this.mensagem(mensagem.texto, mensagem.papel === "pessoa" ? "chat-msg chat-msg-minha" : "chat-msg")
    })
    this.opcoesTarget.hidden = true
    this.conversaValue = id
    this.escolherAba(false)
  }

  // "Nova conversa": volta para o oi e as perguntas prontas; a próxima pergunta começa outra conversa
  novaConversa() {
    this.limparConversa()
    this.opcoesTarget.hidden = false
    this.conversaValue = ""
    this.escolherAba(false)
  }

  // tira tudo menos o oi do começo e as perguntas prontas
  limparConversa() {
    this.mensagensTarget.querySelectorAll(".chat-msg").forEach((mensagem, i) => {
      if (i > 0) mensagem.remove()
    })
    this.mensagensTarget.appendChild(this.opcoesTarget)
  }

  escolherAba(anteriores) {
    this.anterioresTarget.hidden = !anteriores
    this.mensagensTarget.hidden = anteriores
    this.formularioTarget.hidden = anteriores
    this.abaConversaTarget.setAttribute("aria-selected", !anteriores)
    this.abaAnterioresTarget.setAttribute("aria-selected", anteriores)
    if (!anteriores) {
      this.mensagensTarget.scrollTop = this.mensagensTarget.scrollHeight
      this.perguntaTarget.focus()
    }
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
