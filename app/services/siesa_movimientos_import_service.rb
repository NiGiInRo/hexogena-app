class SiesaMovimientosImportService
  def initialize(file, periodo_fiscal)
    @file = file
    @periodo_fiscal = periodo_fiscal
    @empresa = periodo_fiscal.empresa
  end

  def call
    # Idempotencia: eliminar importaciones anteriores de movimientos para este período
    RegistroImportacion
      .where(periodo_fiscal: @periodo_fiscal, tipo: "movimientos")
      .destroy_all

    spreadsheet = Roo::Spreadsheet.open(@file.path, extension: :xlsx)
    sheet = spreadsheet.sheet(0)
    total_filas = [sheet.last_row - 1, 0].max

    registro = RegistroImportacion.create!(
      periodo_fiscal: @periodo_fiscal,
      nombre_archivo: @file.original_filename,
      tipo:           "movimientos",
      estado:         "procesando",
      total_filas:    total_filas
    )

    importadas     = 0
    terceros_nuevos = 0
    errores        = []

    (2..sheet.last_row).each do |i|
      row = sheet.row(i)
      next if row.all?(&:nil?)

      begin
        result = process_row(row, registro)
        if result
          importadas += 1
          terceros_nuevos += 1 if result[:tercero_creado]
        end
      rescue => e
        errores << "Fila #{i}: #{e.message}"
      end
    end

    registro.update!(
      estado:           errores.any? ? "con_errores" : "completado",
      filas_procesadas: importadas,
      errores:          errores.join("\n").presence
    )

    { importadas: importadas, terceros_nuevos: terceros_nuevos, errores: errores, registro: registro }
  end

  private

  def process_row(row, registro)
    # Col 2: CUENTA → "2205 - NACIONALES" → "2205"
    cuenta = parse_cuenta(str(row[2]))
    # Col 3: Auxiliar (8 dígitos) → "22050101"
    auxiliar     = str(row[3])
    desc_auxiliar = str(row[4])

    # Col 5: Nit (con DV), Col 6: Tercero (limpio sin DV)
    nit_raw_col = str(row[5])
    tercero_col = str(row[6])

    nit = parse_tercero_nit(tercero_col, nit_raw_col)
    return nil if nit.blank?

    valores = {
      "cuenta"        => cuenta,
      "auxiliar"      => auxiliar,
      "desc_auxiliar" => desc_auxiliar,
      "saldo_inicial" => num(row[8]),
      "debitos"       => num(row[9]),
      "creditos"      => num(row[10]),
      "saldo_final"   => num(row[11]),
      "neto"          => num(row[12])
    }

    tercero_creado = false
    tercero = Tercero.find_by(empresa: @empresa, numero_identificacion: nit)

    if tercero.nil?
      razon_social = str(row[7])
      tercero = Tercero.create!(
        empresa:               @empresa,
        numero_identificacion: nit,
        razon_social:          razon_social.presence || nit,
        tipo_documento:        nil,
        pais_residencia:       "169"
      )
      tercero_creado = true
    end

    ItemImportacion.create!(
      registro_importacion: registro,
      tercero:              tercero,
      formato:              nil,
      nit_raw:              (nit_raw_col || tercero_col).to_s.strip,
      valores:              valores
    )

    { tercero_creado: tercero_creado }
  end

  def parse_cuenta(val)
    return nil if val.blank?
    # "2205 - NACIONALES" → "2205"
    val.split(" - ").first.to_s.strip
  end

  def parse_tercero_nit(tercero_col, nit_raw_col)
    # Preferir columna "Tercero" (NIT limpio sin DV)
    nit = to_nit_string(tercero_col)

    if nit.blank? && nit_raw_col.present?
      raw = to_nit_string(nit_raw_col)
      nit = raw&.include?("-") ? raw.split("-", 2).first.strip : raw
    end

    nit.presence
  end

  def to_nit_string(val)
    return nil if val.nil?
    s = val.to_s.strip
    s = s.sub(/\.0+\z/, "") if s.match?(/\A\d+\.0+\z/)
    s.presence
  end

  def str(val)
    return nil if val.nil?
    if val.is_a?(Float) && val == val.to_i
      val.to_i.to_s
    elsif val.is_a?(Numeric)
      val.to_s
    else
      val.to_s.strip.presence
    end
  end

  def num(val)
    return 0.0 if val.nil?
    val.to_f
  end
end
