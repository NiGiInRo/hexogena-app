import { Controller } from "@hotwired/stimulus"

const COLUMNAS = {
  "1001": ["pago_deducible","pago_no_deducible","iva_mayor_costo_deducible","iva_mayor_costo_no_deducible","retencion_renta","retencion_asumida_renta","retencion_iva_responsables","retencion_iva_no_residentes"],
  "1003": ["valor_pago_sujeto_retencion","retencion_practicada"],
  "1005": ["impuesto_descontable","iva_devoluciones","iva_mayor_costo"],
  "1006": ["impuesto_generado","iva_recuperado_devoluciones","impuesto_consumo"],
  "1007": ["ingresos_brutos","devoluciones_rebajas_descuentos"],
  "1008": ["saldo_cuentas_por_cobrar"],
  "1009": ["saldo_cuentas_por_pagar"],
  "1010": ["valor_nominal_accion","valor_prima","porcentaje_participacion"],
  "1011": [],
  "1012": ["valor_al_31_12"],
  "2276": ["pagos_salarios","pagos_honorarios","pagos_servicios","pagos_comisiones","pagos_prestaciones","pagos_viaticos","pagos_gastos_representacion","otros_pagos","cesantias_pagadas","cesantias_fondo","pensiones","aportes_salud","aportes_pension","retencion_renta"]
}

const CONCEPTOS = {
  "1001": [[5002,"Honorarios"],[5003,"Comisiones"],[5004,"Servicios"],[5005,"Arrendamientos"],[5006,"Intereses y rendimientos financieros causados"],[5007,"Compra de activos movibles"],[5008,"Compra de activos fijos"],[5010,"Aportes parafiscales SENA, Cajas, ICBF"],[5011,"Pagos a EPS y aportes riesgos laborales"],[5012,"Aportes obligatorios pensiones"],[5013,"Donaciones en dinero"],[5014,"Donaciones en activos"],[5015,"Impuestos como deducción"],[5016,"Los demás costos y deducciones"],[5018,"Primas de reaseguros"],[5019,"Amortizaciones"],[5020,"Activos fijos reales productivos"],[5023,"Pagos exterior — asistencia técnica"],[5024,"Pagos exterior — marcas"],[5025,"Pagos exterior — patentes"],[5026,"Pagos exterior — regalías"],[5027,"Pagos exterior — servicios técnicos"],[5028,"Devolución de pagos y retenciones"],[5029,"Gastos anticipados — Compras"],[5030,"Gastos anticipados — Honorarios"],[5031,"Gastos anticipados — Comisiones"],[5032,"Gastos anticipados — Servicios"],[5033,"Gastos anticipados — Arrendamientos"],[5034,"Gastos anticipados — Intereses"],[5035,"Gastos anticipados — Otros"],[5044,"Loterías, rifas, apuestas"],[5045,"Retención tarjetas débito y crédito"],[5046,"Enajenación activos fijos personas naturales"],[5047,"Siniestros lucro cesante"],[5048,"Siniestros daño emergente"],[5053,"Retenciones timbre"],[5054,"Devolución retenciones timbre"],[5055,"Viáticos"],[5056,"Gastos de representación"],[5058,"Aportes, tasas y contribuciones"],[5059,"Pagos a cooperados"],[5060,"Redención de inversiones"],[5061,"Utilidades pagadas a terceros"],[5063,"Intereses y rendimientos efectivamente pagados"],[5064,"Devolución saldos pensionales"],[5065,"Excedentes pensionales"],[5066,"Impuesto nacional al consumo"],[5067,"Pagos exterior — consultoría"],[5068,"Dividendos — tarifa 0%"],[5069,"Dividendos — tarifa 7.5%"],[5070,"Dividendos — tarifa residual"],[5071,"Dividendos no gravados"],[5072,"Siniestros seguros de vida"],[5073,"Depósitos judiciales"],[5074,"Reintegros depósitos judiciales"],[5075,"Regalías y propiedad intelectual"],[5076,"Utilidades por diferimiento de ingresos"],[5079,"Intereses subcapitalización (Art.118-1)"],[5080,"Proveedores exterior — bienes"],[5081,"Proveedores exterior — servicios"]],
  "1003": [[1301,"Retenciones salarios y pagos laborales"],[1302,"Retenciones por ventas"],[1303,"Retenciones por servicios"],[1304,"Retenciones por honorarios"],[1305,"Retenciones por comisiones"],[1306,"Retenciones intereses y rendimientos"],[1307,"Retenciones por arrendamientos"],[1308,"Retención por otros conceptos"],[1309,"Retención IVA"],[1310,"Retención dividendos y participaciones"],[1311,"Retención enajenación activos fijos"],[1312,"Retención tarjetas débito y crédito"],[1313,"Retención loterías, rifas, apuestas"],[1314,"Retención impuesto de timbre"],[1320,"Retención dividendos sociedades nacionales (Art.242-1)"]],
  "1005": [],
  "1006": [],
  "1007": [[4001,"Ingresos brutos actividades ordinarias"],[4002,"Otros ingresos brutos"],[4003,"Ingresos intereses y rendimientos"],[4004,"Ingresos intereses créditos hipotecarios"],[4005,"Ingresos por consorcios o uniones temporales"],[4006,"Ingresos por mandato o administración delegada"],[4007,"Ingresos exploración y explotación hidrocarburos"],[4008,"Ingresos a través de fiducia"],[4009,"Ingresos a través de terceros (beneficiario)"],[4011,"Ingresos joint venture"],[4012,"Ingresos cuentas en participación"],[4013,"Ingresos convenios con entidades públicas"],[4014,"Ingresos puntos premio redimidos"],[4015,"Ingresos puntos premio vencidos"],[4016,"Ingresos puntos — años anteriores"],[4017,"Ingresos recuperaciones costos y deducciones"],[4018,"Ingresos diferencia en cambio"],[4019,"Ingresos brutos ganancia ocasional"],[4020,"Venta de acciones — renta"],[4021,"Venta de acciones — ganancia ocasional"]],
  "1008": [[1315,"Cuentas por cobrar a clientes"],[1316,"Cuentas por cobrar a accionistas/socios"],[1317,"Otras cuentas por cobrar"],[1318,"Deterioro de cartera (valor fiscal)"]],
  "1009": [[2201,"Pasivos con proveedores nacionales"],[2202,"Pasivos con vinculadas y accionistas"],[2203,"Obligaciones financieras"],[2204,"Pasivos por impuestos, gravámenes y tasas"],[2205,"Costos y gastos por pagar"],[2206,"Los demás pasivos"]],
  "1010": [],
  "1011": [],
  "1012": [[1110,"Cuentas corrientes/ahorro nacionales al 31-dic"],[1115,"Cuentas corrientes/ahorro del exterior"],[1200,"Bonos"],[1201,"Certificados de depósito a término"],[1202,"Títulos de inversión"]],
  "2276": []
}

// Formatos sin columna Concepto
const SIN_CONCEPTO = ["1005","1006","1010","1011","2276"]

export default class extends Controller {
  static targets = ["formato", "concepto", "columna"]

  formatoChanged() {
    const formato = this.formatoTarget.value
    this._actualizarConcepto(formato)
    this._actualizarColumna(formato)
  }

  _actualizarConcepto(formato) {
    if (!this.hasConceptoTarget) return
    const select = this.conceptoTarget
    const valorActual = select.dataset.selected || ""
    const sinConcepto = !formato || SIN_CONCEPTO.includes(formato)

    if (sinConcepto) {
      select.innerHTML = '<option value="">— sin concepto —</option>'
      select.disabled = true
      select.style.display = "none"
    } else {
      select.style.display = ""
      select.disabled = false
      select.innerHTML = '<option value="">— concepto —</option>'
      const conceptos = CONCEPTOS[formato] || []
      conceptos.forEach(([codigo, desc]) => {
        const opt = document.createElement("option")
        opt.value = codigo
        opt.textContent = `${codigo} — ${desc}`
        if (String(codigo) === String(valorActual)) opt.selected = true
        select.appendChild(opt)
      })
    }
  }

  _actualizarColumna(formato) {
    if (!this.hasColumnaTarget) return
    const select = this.columnaTarget
    const valorActual = select.dataset.selected || ""

    select.innerHTML = '<option value="">— columna —</option>'
    const columnas = COLUMNAS[formato] || []
    columnas.forEach(col => {
      const opt = document.createElement("option")
      opt.value = col
      opt.textContent = col.replaceAll("_", " ")
      if (col === valorActual) opt.selected = true
      select.appendChild(opt)
    })
    select.disabled = columnas.length === 0
  }
}
