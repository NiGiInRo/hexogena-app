import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["departamento", "municipio"]

  connect() {
    if (this.departamentoTarget.value) {
      this.load()
    }
  }

  async load() {
    const dept = this.departamentoTarget.value
    const selected = this.municipioTarget.dataset.selected || ""

    if (!dept) {
      this.municipioTarget.innerHTML = '<option value="">— Seleccione municipio —</option>'
      return
    }

    const resp = await fetch(`/municipios?codigo_departamento=${encodeURIComponent(dept)}`)
    const items = await resp.json()

    this.municipioTarget.innerHTML = '<option value="">— Seleccione municipio —</option>'
    items.forEach(m => {
      const opt = new Option(`${m.codigo} — ${m.nombre}`, m.codigo, false, m.codigo === selected)
      this.municipioTarget.add(opt)
    })
  }
}
