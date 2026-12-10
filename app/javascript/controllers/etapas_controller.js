import { Controller } from "@hotwired/stimulus"

// Cadastro de pet em partes: uma de cada vez, com a barra mostrando onde a pessoa está.
// Só deixa seguir se a parte atual estiver preenchida. Na última, mostra o card como vai ficar.
export default class extends Controller {
  static targets = ["passo", "etapa", "barra", "voltar", "continuar", "enviar", "porte",
                    "nome", "previaFoto", "previaNome", "previaSexo", "previaLinha", "previaPills"]

  connect() {
    // se o Rails voltou com erro, começa na parte que deu erro
    const comErro = this.passoTargets.findIndex((p) => p.querySelector(".is-invalid, .invalid-feedback, .error"))
    this.atualizar()
    this.mostrar(comErro >= 0 ? comErro : 0, false)
  }

  continuar() {
    if (this.preenchido(this.atual)) this.mostrar(this.atual + 1)
  }

  voltar() {
    this.mostrar(this.atual - 1)
  }

  // clicar numa parte lá em cima: para frente, só se as do meio estiverem preenchidas
  ir(event) {
    const destino = event.params.indice
    for (let i = this.atual; i < destino; i++) {
      if (!this.preenchido(i)) return this.mostrar(i)
    }
    this.mostrar(destino)
  }

  // envia uma vez só: o envio demora (sobe as fotos) e um segundo clique cadastrava o pet duas vezes
  enviar(event) {
    if (this.enviando) return event.preventDefault()
    this.enviando = true
    this.enviarTarget.classList.add("enviando")
    this.enviarTarget.querySelector(".botao-txt").textContent = "Enviando…"
  }

  // Enter num campo de texto passa para a próxima parte, em vez de enviar
  enter(event) {
    if (event.target.tagName === "TEXTAREA") return
    event.preventDefault()
    if (this.atual < this.passoTargets.length - 1) this.continuar()
  }

  mostrar(indice, focar = true) {
    this.atual = Math.max(0, Math.min(this.passoTargets.length - 1, indice))
    const ultima = this.atual === this.passoTargets.length - 1
    this.passoTargets.forEach((p, i) => (p.hidden = i !== this.atual))
    this.etapaTargets.forEach((e, i) => {
      e.classList.toggle("atual", i === this.atual)
      e.classList.toggle("feita", i < this.atual)
    })
    this.barraTarget.style.width = `${((this.atual + 0.5) / this.passoTargets.length) * 100}%`
    this.voltarTarget.style.visibility = this.atual === 0 ? "hidden" : "visible"
    this.continuarTarget.hidden = ultima
    this.enviarTarget.hidden = !ultima
    // as molduras das fotos precisam medir de novo quando a parte aparece
    window.dispatchEvent(new Event("etapa-mostrada"))
    this.atualizar()
    const campo = this.passoTargets[this.atual].querySelector("input[type=text]")
    if (focar && campo && !campo.value) campo.focus()
  }

  // a parte está preenchida? se não, o navegador mostra o que falta
  preenchido(indice) {
    const campos = this.passoTargets[indice].querySelectorAll("input, textarea")
    for (const campo of campos) {
      if (!campo.checkValidity()) {
        this.mostrar(indice)
        campo.reportValidity()
        return false
      }
    }
    return true
  }

  // espécie, nome, sexo, idade, saúde: troca o bicho do lado, o porte e o card da revisão
  atualizar() {
    const marcado = (campo) => this.element.querySelector(`input[name="pet[${campo}]"]:checked`)?.value || ""
    const ligado = (campo) => this.element.querySelector(`input[type=checkbox][name="pet[${campo}]"]`)?.checked
    const especie = marcado("especie")
    const sexo = marcado("sexo")
    const femea = sexo === "fêmea"
    const maiuscula = (t) => t.charAt(0).toUpperCase() + t.slice(1)

    this.element.classList.toggle("gato-escolhido", especie === "gato")
    // porte só para cachorro: com gato, some e não é obrigatório
    this.porteTarget.hidden = especie === "gato"
    this.porteTarget.querySelectorAll("input").forEach((i) => (i.disabled = especie === "gato"))

    this.previaNomeTarget.textContent = this.nomeTarget.value.trim() || "Sem nome"
    this.previaSexoTarget.textContent = maiuscula(sexo)
    this.previaLinhaTarget.textContent = [maiuscula(especie), marcado("idade")].filter(Boolean).join(" · ")
    const pills = []
    if (especie === "cachorro" && marcado("porte")) pills.push(`Porte ${marcado("porte")}`)
    if (ligado("castrado")) pills.push(femea ? "Castrada" : "Castrado")
    if (ligado("vacinado")) pills.push(femea ? "Vacinada" : "Vacinado")
    this.previaPillsTarget.innerHTML = pills.map((p) => `<span class="pill">${p}</span>`).join("")

    // foto da capa: a primeira moldura (foto nova escolhida agora, ou a que já estava salva)
    const moldura = this.element.querySelector(".molduras .moldura:not([hidden])")
    const capa = moldura?.querySelector("img")
    if (!capa) this.previaFotoTarget.innerHTML = ""
    if (capa?.src) {
      let img = this.previaFotoTarget.querySelector("img")
      if (!img) { img = document.createElement("img"); this.previaFotoTarget.appendChild(img) }
      if (img.dataset.de !== capa.src) { img.src = capa.src; img.dataset.de = capa.src }
      // mostra o mesmo pedaço que foi enquadrado na moldura
      const [x, y, w, h] = moldura.querySelector("input[type=hidden][name*=recorte]").value.split(",").map(Number)
      if (w && h) {
        Object.assign(img.style, { position: "absolute", objectFit: "fill", maxWidth: "none",
          width: `${100 / w}%`, height: `${100 / h}%`, left: `${(-x / w) * 100}%`, top: `${(-y / h) * 100}%` })
      } else {
        img.removeAttribute("style")
      }
    }
  }
}
