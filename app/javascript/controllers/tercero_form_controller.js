import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tipoDocumento", "camposNatural", "camposJuridica"]
  static values = { tiposJuridica: Array }

  connect() {
    this.toggle()
  }

  toggle() {
    const tipo = this.tipoDocumentoTarget.value
    const esJuridica = this.tiposJuridicaValue.includes(tipo)

    this.camposJuridicaTargets.forEach(el => el.classList.toggle("d-none", !esJuridica))
    this.camposNaturalTargets.forEach(el => el.classList.toggle("d-none", esJuridica))
  }
}
