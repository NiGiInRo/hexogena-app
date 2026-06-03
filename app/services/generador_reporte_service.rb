class GeneradorReporteService
  UMBRALES = {
    "1001" => 149_397,
    "1008" => 597_588,
    "1009" => 597_588
  }.freeze

  CABECERAS_COMUNES = [
    "Tipo de documento",
    "Número de identificación",
    "DV",
    "Primer apellido",
    "Segundo apellido",
    "Primer nombre",
    "Otros nombres",
    "Razón social",
    "Dirección",
    "Código dpto",
    "Código mcp",
    "País de residencia o domicilio"
  ].freeze

  # Cabeceras por formato. Los formatos con Concepto lo llevan como primera columna.
  CABECERAS_POR_FORMATO = {
    "1001" => ["Concepto"] + CABECERAS_COMUNES + [
      "Pago o abono en cuenta deducible",
      "Pago o abono en cuenta NO deducible",
      "IVA mayor valor del costo o gasto, deducible",
      "IVA mayor valor del costo o gasto, NO deducible",
      "Retención en la fuente practicada Renta",
      "Retención en la fuente asumida Renta",
      "Retención IVA practicada a responsables del IVA",
      "Retención IVA practicada a no residentes o no domiciliados"
    ],
    "1003" => ["Concepto"] + CABECERAS_COMUNES + [
      "Valor acumulado del pago o abono sujeto a Retención",
      "Retención que le practicaron"
    ],
    "1005" => CABECERAS_COMUNES + [
      "Impuesto Descontable",
      "IVA resultante por devoluciones en ventas anuladas, rescindidas o resueltas",
      "IVA tratado como mayor valor del costo o gasto (Art.490 E.T)"
    ],
    "1006" => CABECERAS_COMUNES + [
      "Impuesto generado",
      "IVA recuperado en devoluciones en compras anuladas, rescindidas o resueltas",
      "Impuesto al consumo"
    ],
    "1007" => ["Concepto"] + [
      "Tipo de documento",
      "Número de identificación",
      "DV",
      "Primer apellido",
      "Segundo apellido",
      "Primer nombre",
      "Otros nombres",
      "Razón social",
      "Dirección",
      "País de residencia o domicilio",
      "Ingresos brutos recibidos",
      "Devoluciones, rebajas y descuentos"
    ],
    "1008" => ["Concepto"] + CABECERAS_COMUNES + [
      "Saldo cuentas por cobrar al 31-12"
    ],
    "1009" => ["Concepto"] + CABECERAS_COMUNES + [
      "Saldo cuentas por pagar al 31-12"
    ],
    "1010" => CABECERAS_COMUNES + [
      "Valor nominal de la acción, aporte o derecho social a 31-12",
      "Valor prima en colocación de acciones a 31-12",
      "Porcentaje de participación"
    ],
    "1011" => ["Formato 1011 — Declaraciones tributarias propias (completar manualmente)"],
    "1012" => ["Concepto"] + CABECERAS_COMUNES + ["Valor al 31-12"],
    "2276" => CABECERAS_COMUNES + [
      "Pagos por salarios",
      "Pagos por honorarios",
      "Pagos por servicios",
      "Pagos por comisiones",
      "Pagos por prestaciones sociales",
      "Pagos por viáticos",
      "Pagos por gastos de representación",
      "Otros pagos",
      "Cesantías e intereses pagados al empleado",
      "Cesantías consignadas al fondo",
      "Pensiones de jubilación, vejez o invalidez",
      "Aportes obligatorios salud (cargo trabajador)",
      "Aportes obligatorios pensiones (cargo trabajador)",
      "Retenciones en la fuente por rentas de trabajo"
    ]
  }.freeze

  def initialize(periodo_fiscal, reporte)
    @periodo_fiscal = periodo_fiscal
    @empresa = periodo_fiscal.empresa
    @reporte = reporte
  end

  def call
    filepath = generar_xlsx
    @reporte.update!(
      estado: "listo",
      archivo_path: filepath,
      generado_en: Time.current
    )
    filepath
  rescue
    @reporte.update!(estado: "con_errores")
    raise
  end

  private

  def generar_xlsx
    datos = calcular_datos

    filename = "exogena_#{@empresa.nit}_#{@periodo_fiscal.anio}.xlsx"
    dirpath  = Rails.root.join("storage", "reportes")
    FileUtils.mkdir_p(dirpath)
    filepath = dirpath.join(filename)

    package = Axlsx::Package.new
    wb      = package.workbook

    header_style = wb.styles.add_style(
      b: true,
      bg_color: "D9E1F2",
      fg_color: "1F3864",
      border: { style: :thin, color: "AAAAAA" },
      alignment: { wrap_text: true, horizontal: :center }
    )

    MapeoConcepto::FORMATOS.each do |formato|
      filas     = datos[formato] || {}
      cabeceras = CABECERAS_POR_FORMATO.fetch(formato, [])

      wb.add_worksheet(name: formato) do |ws|
        ws.add_row cabeceras, style: header_style

        filas.each_value do |tercero_filas|
          tercero_filas.each_value do |fila_data|
            row = construir_fila(fila_data, formato)
            ws.add_row row unless row.empty?
          end
        end
      end
    end

    package.serialize(filepath.to_s)
    "storage/reportes/#{filename}"
  end

  def calcular_datos
    # datos[formato][tercero_id][concepto_dian] = { tercero:, concepto_dian:, valores: {} }
    datos = Hash.new { |h, k| h[k] = Hash.new { |h2, k2| h2[k2] = {} } }

    mapeos = MapeoConcepto
               .where(empresa: @empresa)
               .where.not(formato: [nil, ""])
               .where.not(columna_valor: [nil, ""])
               .where.not(campo_movimiento: [nil, ""])
               .index_by(&:cuenta_auxiliar)

    items = ItemImportacion
              .joins(:registro_importacion)
              .where(registro_importaciones: { periodo_fiscal_id: @periodo_fiscal.id })
              .includes(:tercero)

    items.each do |item|
      auxiliar = item.valores["auxiliar"]
      next if auxiliar.blank?

      mapeo = mapeos[auxiliar]
      next if mapeo.nil?

      tercero = item.tercero
      next if tercero.nil?

      valor         = item.valores[mapeo.campo_movimiento].to_f
      concepto_key  = mapeo.concepto_dian.to_s  # nil → ""

      fila = datos[mapeo.formato][tercero.id][concepto_key] ||= {
        tercero:      tercero,
        concepto_dian: mapeo.concepto_dian,
        valores:       Hash.new(0.0)
      }
      fila[:valores][mapeo.columna_valor] += valor
    end

    aplicar_umbrales(datos)
    datos
  end

  # Umbrales aplicados por tercero (suma de todos sus conceptos en el formato)
  def aplicar_umbrales(datos)
    UMBRALES.each do |formato, umbral|
      next unless datos.key?(formato)

      datos[formato].reject! do |_tercero_id, tercero_filas|
        total = tercero_filas.values.sum { |fd| fd[:valores].values.sum(&:abs) }
        total < umbral
      end
    end
  end

  def construir_fila(fila_data, formato)
    t        = fila_data[:tercero]
    valores  = fila_data[:valores]
    columnas = MapeoConcepto::COLUMNAS_POR_FORMATO[formato] || []

    return [] if formato == "1011"

    con_concepto = MapeoConcepto::FORMATOS_CON_CONCEPTO.include?(formato)
    tiene_dv     = Tercero::TIPOS_JURIDICA.include?(t.tipo_documento)

    tercero_cols = if formato == "1007"
      [
        DianSanitizer.tipo_documento(t.tipo_documento),
        DianSanitizer.nit(t.numero_identificacion),
        tiene_dv ? DianSanitizer.dv(t.dv) : nil,
        DianSanitizer.nombre(t.primer_apellido),
        DianSanitizer.nombre(t.segundo_apellido),
        DianSanitizer.nombre(t.primer_nombre),
        DianSanitizer.nombre(t.otros_nombres),
        DianSanitizer.nombre(t.razon_social),
        DianSanitizer.direccion(t.direccion),
        t.pais_residencia
      ]
    else
      [
        DianSanitizer.tipo_documento(t.tipo_documento),
        DianSanitizer.nit(t.numero_identificacion),
        tiene_dv ? DianSanitizer.dv(t.dv) : nil,
        DianSanitizer.nombre(t.primer_apellido),
        DianSanitizer.nombre(t.segundo_apellido),
        DianSanitizer.nombre(t.primer_nombre),
        DianSanitizer.nombre(t.otros_nombres),
        DianSanitizer.nombre(t.razon_social),
        DianSanitizer.direccion(t.direccion),
        DianSanitizer.codigo_departamento(t.codigo_departamento),
        t.codigo_municipio,
        t.pais_residencia
      ]
    end

    valor_cols = columnas.map { |col| DianSanitizer.valor(valores[col]) }

    row = []
    row << fila_data[:concepto_dian] if con_concepto
    row + tercero_cols + valor_cols
  end
end
