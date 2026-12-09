import { Controller } from "@hotwired/stimulus"

// CEP: aceita só números e põe o hífen depois do quinto (00000-000)
export default class extends Controller {
  formatar() {
    const numeros = this.element.value.replace(/\D/g, "").slice(0, 8)
    this.element.value = numeros.length > 5 ? `${numeros.slice(0, 5)}-${numeros.slice(5)}` : numeros
  }
}
