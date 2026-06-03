class ValidadorReporteService
  UMBRALES = {
    "1001" => 149_397,
    "1008" => 597_588,
    "1009" => 597_588
  }.freeze

  CAMPOS_MOVIMIENTO = %w[debitos creditos saldo_final neto].freeze

  Resultado = Struct.new(:severidad, :categoria, :tercero_nit, :descripcion, keyword_init: true)

  def initialize(periodo_fiscal)
    @periodo_fiscal = periodo_fiscal
    @empresa        = periodo_fiscal.empresa
    @resultados     = []
  end

  def call
    validar_terceros
    validar_valores_cero_2276
    validar_cuentas_sin_mapeo
    informar_umbrales

    {
      errores:      @resultados.select { |r| r.severidad == :error },
      advertencias: @resultados.select { |r| r.severidad == :advertencia },
      informativos: @resultados.select { |r| r.severidad == :informativo }
    }
  end

  private

  def items_del_periodo
    @items_del_periodo ||= ItemImportacion
      .joins(:registro_importacion)
      .where(registro_importaciones: { periodo_fiscal_id: @periodo_fiscal.id })
      .includes(:tercero)
      .to_a
  end

  def terceros_con_items
    @terceros_con_items ||= items_del_periodo.map(&:tercero).compact.uniq(&:id)
  end

  def validar_terceros
    terceros_con_items.each do |t|
      nit = t.numero_identificacion

      if t.tipo_documento.blank?
        agregar(:error, "tercero_sin_tipo_doc", nit,
                "Sin tipo de documento — la DIAN rechaza el registro")
      end

      if t.direccion.blank?
        agregar(:advertencia, "tercero_sin_direccion", nit, "Sin dirección")
      end

      if t.codigo_municipio.blank?
        agregar(:advertencia, "tercero_sin_municipio", nit, "Sin código de municipio")
      end

      if t.codigo_departamento.blank?
        agregar(:advertencia, "tercero_sin_departamento", nit, "Sin código de departamento")
      end

      nit_sanitizado = DianSanitizer.nit(nit)
      if nit_sanitizado.present? && nit_sanitizado !~ /\A\d+\z/
        agregar(:error, "nit_invalido", nit,
                "NIT inválido después de sanitizar: '#{nit_sanitizado}'")
      end
    end
  end

  def validar_valores_cero_2276
    items_2276 = items_del_periodo.select { |i| i.formato == "2276" }
    return if items_2276.empty?

    items_2276.group_by(&:tercero_id).each do |_tid, items|
      tercero = items.first.tercero
      next if tercero.nil?

      total = items.sum do |item|
        CAMPOS_MOVIMIENTO.sum { |campo| item.valores[campo].to_f.abs }
      end

      if total.zero?
        agregar(:advertencia, "valores_cero_2276", tercero.numero_identificacion,
                "Formato 2276: todos los valores de pago son cero")
      end
    end
  end

  def validar_cuentas_sin_mapeo
    mapeos_existentes = MapeoConcepto
      .where(empresa: @empresa)
      .where.not(formato: [nil, ""])
      .pluck(:cuenta_auxiliar)
      .to_set

    auxiliares_usadas = items_del_periodo
      .map { |i| i.valores["auxiliar"] }
      .compact
      .uniq

    sin_mapeo = auxiliares_usadas.reject { |a| mapeos_existentes.include?(a) }
    return if sin_mapeo.empty?

    muestra = sin_mapeo.first(5).join(", ")
    sufijo  = sin_mapeo.count > 5 ? " y #{sin_mapeo.count - 5} más" : ""
    agregar(:advertencia, "cuentas_sin_mapeo", nil,
            "#{sin_mapeo.count} cuenta(s) auxiliar(es) sin mapeo: #{muestra}#{sufijo}")
  end

  def informar_umbrales
    mapeos = MapeoConcepto
      .where(empresa: @empresa)
      .where.not(formato: [nil, ""])
      .index_by(&:cuenta_auxiliar)

    totales = Hash.new { |h, k| h[k] = Hash.new(0.0) }

    items_del_periodo.each do |item|
      auxiliar = item.valores["auxiliar"]
      next if auxiliar.blank?

      mapeo = mapeos[auxiliar]
      next unless mapeo && UMBRALES.key?(mapeo.formato)
      next if item.tercero_id.nil?

      valor = item.valores[mapeo.campo_movimiento].to_f.abs
      totales[mapeo.formato][item.tercero_id] += valor
    end

    UMBRALES.each do |formato, umbral|
      next unless totales.key?(formato)

      excluidos = totales[formato].count { |_, total| total < umbral }
      next if excluidos.zero?

      umbral_fmt = format_pesos(umbral)
      agregar(:informativo, "umbral_#{formato}", nil,
              "Formato #{formato}: #{excluidos} tercero(s) quedarán excluidos por no alcanzar el umbral mínimo de #{umbral_fmt}")
    end
  end

  def agregar(severidad, categoria, tercero_nit, descripcion)
    @resultados << Resultado.new(
      severidad:   severidad,
      categoria:   categoria,
      tercero_nit: tercero_nit,
      descripcion: descripcion
    )
  end

  def format_pesos(valor)
    "$#{valor.to_s.reverse.scan(/.{1,3}/).join('.').reverse}"
  end
end
