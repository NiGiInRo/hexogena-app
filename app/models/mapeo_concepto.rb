class MapeoConcepto < ApplicationRecord
  FORMATOS = %w[1001 1003 1005 1006 1007 1008 1009 1010 1011 1012 2276].freeze

  # Formatos que llevan columna "Concepto" en el prevalidador DIAN
  FORMATOS_CON_CONCEPTO = %w[1001 1003 1007 1008 1009 1012].freeze
  # Formatos sin columna Concepto (solo tercero + valores)
  FORMATOS_SIN_CONCEPTO = %w[1005 1006 1010 1011 2276].freeze

  COLUMNAS_POR_FORMATO = {
    "1001" => %w[pago_deducible pago_no_deducible iva_mayor_costo_deducible
                 iva_mayor_costo_no_deducible retencion_renta retencion_asumida_renta
                 retencion_iva_responsables retencion_iva_no_residentes],
    "1003" => %w[valor_pago_sujeto_retencion retencion_practicada],
    "1005" => %w[impuesto_descontable iva_devoluciones iva_mayor_costo],
    "1006" => %w[impuesto_generado iva_recuperado_devoluciones impuesto_consumo],
    "1007" => %w[ingresos_brutos devoluciones_rebajas_descuentos],
    "1008" => %w[saldo_cuentas_por_cobrar],
    "1009" => %w[saldo_cuentas_por_pagar],
    "1010" => %w[valor_nominal_accion valor_prima porcentaje_participacion],
    "1011" => [],
    "1012" => %w[valor_al_31_12],
    "2276" => %w[pagos_salarios pagos_honorarios pagos_servicios pagos_comisiones
                 pagos_prestaciones pagos_viaticos pagos_gastos_representacion
                 otros_pagos cesantias_pagadas cesantias_fondo pensiones
                 aportes_salud aportes_pension retencion_renta]
  }.freeze

  # Conceptos DIAN por formato — [código, descripción]
  # Fuente: Resolución DIAN año gravable 2025
  CONCEPTOS_POR_FORMATO = {
    "1001" => [
      [5002, "Honorarios"],
      [5003, "Comisiones"],
      [5004, "Servicios"],
      [5005, "Arrendamientos"],
      [5006, "Intereses y rendimientos financieros causados"],
      [5007, "Compra de activos movibles (Art.60 E.T.)"],
      [5008, "Compra de activos fijos (Art.60 E.T.)"],
      [5010, "Aportes parafiscales SENA, Cajas, ICBF"],
      [5011, "Pagos a EPS y aportes riesgos laborales"],
      [5012, "Aportes obligatorios pensiones"],
      [5013, "Donaciones en dinero (Art.125 E.T.)"],
      [5014, "Donaciones en activos diferentes a dinero"],
      [5015, "Impuestos solicitados como deducción"],
      [5016, "Los demás costos y deducciones"],
      [5018, "Primas de reaseguros pagados"],
      [5019, "Amortizaciones realizadas"],
      [5020, "Compra activos fijos reales productivos (deducción)"],
      [5023, "Pagos al exterior por asistencia técnica"],
      [5024, "Pagos al exterior por marcas"],
      [5025, "Pagos al exterior por patentes"],
      [5026, "Pagos al exterior por regalías"],
      [5027, "Pagos al exterior por servicios técnicos"],
      [5028, "Devolución de pagos y retenciones"],
      [5029, "Gastos anticipados — Compras"],
      [5030, "Gastos anticipados — Honorarios"],
      [5031, "Gastos anticipados — Comisiones"],
      [5032, "Gastos anticipados — Servicios"],
      [5033, "Gastos anticipados — Arrendamientos"],
      [5034, "Gastos anticipados — Intereses"],
      [5035, "Gastos anticipados — Otros conceptos"],
      [5044, "Loterías, rifas, apuestas y similares"],
      [5045, "Retención ingresos tarjetas débito y crédito"],
      [5046, "Enajenación activos fijos personas naturales"],
      [5047, "Siniestros por lucro cesante"],
      [5048, "Siniestros por daño emergente"],
      [5053, "Retenciones a título de timbre"],
      [5054, "Devolución retenciones impuesto de timbre"],
      [5055, "Viáticos"],
      [5056, "Gastos de representación"],
      [5058, "Aportes, tasas y contribuciones (deducción)"],
      [5059, "Pagos a cooperados"],
      [5060, "Redención de inversiones — reembolso capital"],
      [5061, "Utilidades pagadas a terceros diferentes al declarante"],
      [5063, "Intereses y rendimientos financieros efectivamente pagados"],
      [5064, "Devolución saldos aportes pensionales"],
      [5065, "Excedentes pensionales de libre disponibilidad"],
      [5066, "Impuesto nacional al consumo"],
      [5067, "Pagos al exterior por consultoría"],
      [5068, "Dividendos — exigibles tarifa 0%"],
      [5069, "Dividendos — exigibles tarifa 7,5%"],
      [5070, "Dividendos — exigibles tarifa residual"],
      [5071, "Dividendos no gravados"],
      [5072, "Siniestros por seguros de vida"],
      [5073, "Desembolsos por depósitos judiciales"],
      [5074, "Reintegros de depósitos judiciales"],
      [5075, "Regalías y explotación propiedad intelectual"],
      [5076, "Utilidades distribuidas por diferimiento de ingresos"],
      [5079, "Intereses deuda vinculados — subcapitalización (Art.118-1)"],
      [5080, "Pagos a proveedores del exterior — bienes"],
      [5081, "Pagos a proveedores del exterior — servicios"]
    ],
    "1003" => [
      [1301, "Retenciones por salarios y pagos laborales"],
      [1302, "Retenciones por ventas"],
      [1303, "Retenciones por servicios"],
      [1304, "Retenciones por honorarios"],
      [1305, "Retenciones por comisiones"],
      [1306, "Retenciones por intereses y rendimientos financieros"],
      [1307, "Retenciones por arrendamientos"],
      [1308, "Retención por otros conceptos"],
      [1309, "Retención IVA"],
      [1310, "Retención por dividendos y participaciones"],
      [1311, "Retención por enajenación de activos fijos"],
      [1312, "Retención por ingresos tarjetas débito y crédito"],
      [1313, "Retención por loterías, rifas, apuestas"],
      [1314, "Retención por impuesto de timbre"],
      [1320, "Retención dividendos sociedades nacionales (Art.242-1)"]
    ],
    "1005" => [],
    "1006" => [],
    "1007" => [
      [4001, "Ingresos brutos actividades ordinarias"],
      [4002, "Otros ingresos brutos"],
      [4003, "Ingresos por intereses y rendimientos financieros"],
      [4004, "Ingresos por intereses créditos hipotecarios"],
      [4005, "Ingresos a través de consorcios o uniones temporales"],
      [4006, "Ingresos a través de mandato o administración delegada"],
      [4007, "Ingresos por exploración y explotación de hidrocarburos"],
      [4008, "Ingresos a través de fiducia"],
      [4009, "Ingresos a través de terceros (beneficiario)"],
      [4011, "Ingresos a través de joint venture"],
      [4012, "Ingresos a través de cuentas en participación"],
      [4013, "Ingresos a través de convenios con entidades públicas"],
      [4014, "Ingresos por ventas con puntos premio redimidos"],
      [4015, "Ingresos por puntos premio vencidos"],
      [4016, "Ingresos por ventas con puntos — años anteriores"],
      [4017, "Ingresos por recuperaciones de costos y deducciones"],
      [4018, "Ingresos por diferencia en cambio"],
      [4019, "Ingresos brutos ganancia ocasional"],
      [4020, "Ingresos por venta de acciones — renta"],
      [4021, "Ingresos por venta de acciones — ganancia ocasional"]
    ],
    "1008" => [
      [1315, "Cuentas por cobrar a clientes"],
      [1316, "Cuentas por cobrar a accionistas, socios, comuneros"],
      [1317, "Otras cuentas por cobrar"],
      [1318, "Deterioro de cartera (valor fiscal)"]
    ],
    "1009" => [
      [2201, "Pasivos con proveedores nacionales"],
      [2202, "Pasivos con compañías vinculadas y accionistas"],
      [2203, "Obligaciones financieras"],
      [2204, "Pasivos por impuestos, gravámenes y tasas"],
      [2205, "Costos y gastos por pagar"],
      [2206, "Los demás pasivos"]
    ],
    "1010" => [],
    "1011" => [],
    "1012" => [
      [1110, "Cuentas corrientes y/o ahorro nacionales al 31-dic"],
      [1115, "Cuentas corrientes y/o ahorro del exterior"],
      [1200, "Bonos"],
      [1201, "Certificados de depósito a término"],
      [1202, "Títulos de inversión"]
    ],
    "2276" => []
  }.freeze

  CAMPOS_MOVIMIENTO = %w[debitos creditos saldo_final neto].freeze

  belongs_to :empresa

  validates :cuenta_auxiliar, presence: true
  validates :cuenta_auxiliar, uniqueness: { scope: :empresa_id }
  validates :formato, inclusion: { in: FORMATOS }, allow_blank: true
  validates :campo_movimiento, inclusion: { in: CAMPOS_MOVIMIENTO }, allow_blank: true

  def asignado?
    formato.present?
  end

  def con_concepto?
    FORMATOS_CON_CONCEPTO.include?(formato)
  end
end
