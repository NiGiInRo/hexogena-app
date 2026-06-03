class SiesaTercerosImportService
  TIPO_DOC_MAP = {
    "N" => "NIT",
    "C" => "CC",
    "X" => "CE"
  }.freeze

  def initialize(file, periodo_fiscal)
    @file = file
    @periodo_fiscal = periodo_fiscal
    @empresa = periodo_fiscal.empresa
  end

  def call
    spreadsheet = Roo::Spreadsheet.open(@file.path, extension: :xlsx)
    sheet = spreadsheet.sheet(0)
    total_filas = [sheet.last_row - 1, 0].max

    registro = RegistroImportacion.create!(
      periodo_fiscal: @periodo_fiscal,
      nombre_archivo: @file.original_filename,
      tipo:           "terceros",
      estado:         "procesando",
      total_filas:    total_filas
    )

    creados    = 0
    actualizados = 0
    errores    = []

    (2..sheet.last_row).each do |i|
      row = sheet.row(i)
      next if row.all?(&:nil?)

      begin
        result = process_row(row)
        case result
        when :created  then creados += 1
        when :updated  then actualizados += 1
        end
      rescue => e
        errores << "Fila #{i}: #{e.message}"
      end
    end

    registro.update!(
      estado:           errores.any? ? "con_errores" : "completado",
      filas_procesadas: creados + actualizados,
      errores:          errores.join("\n").presence
    )

    { creados: creados, actualizados: actualizados, errores: errores, registro: registro }
  end

  private

  def process_row(row)
    tipo_tercero = str(row[0])
    tipo_id      = str(row[1])&.upcase
    numero_con_dv = str(row[2])
    codigo        = str(row[3])
    apellido1     = str(row[4])
    apellido2     = str(row[5])
    nombres       = str(row[6])
    razon_social  = str(row[7])
    direccion     = str(row[8])
    cod_depto     = str(row[9])
    cod_ciudad    = str(row[10])
    # col 11 = Ciudad (referencial, ignorar)
    # col 12 = CIIU (ignorar)
    # col 13 = Desc. CIIU (ignorar)
    email         = str(row[14])

    nit, dv = parse_nit(numero_con_dv, codigo)
    return nil if nit.blank?

    tipo_doc     = TIPO_DOC_MAP[tipo_id] || "SIN_NIT"
    es_extranjero = tipo_id == "X"

    codigo_departamento = nil
    codigo_municipio    = nil

    unless es_extranjero
      if cod_depto.present? && cod_depto =~ /\A\d+\z/ && cod_ciudad.present?
        depto_code  = cod_depto.rjust(2, "0")
        ciudad_code = cod_ciudad.rjust(3, "0")
        mun_code    = depto_code + ciudad_code
        if Municipio.exists?(mun_code)
          codigo_departamento = depto_code
          codigo_municipio    = mun_code
        end
      end
    end

    es_natural = tipo_tercero.to_s.downcase.include?("natural")

    attrs = {
      tipo_documento:      tipo_doc,
      dv:                  dv,
      razon_social:        razon_social,
      direccion:           direccion,
      codigo_departamento: codigo_departamento,
      codigo_municipio:    codigo_municipio,
      email:               email
    }

    if es_natural
      attrs[:primer_apellido]  = apellido1
      attrs[:segundo_apellido] = apellido2
      attrs[:primer_nombre]    = nombres
    end

    tercero = Tercero.find_or_initialize_by(
      empresa:               @empresa,
      numero_identificacion: nit
    )
    is_new = tercero.new_record?
    tercero.assign_attributes(attrs)
    tercero.save!

    is_new ? :created : :updated
  end

  def parse_nit(numero_con_dv, codigo)
    nit = to_nit_string(codigo).presence || to_nit_string(numero_con_dv)
    return [nil, nil] if nit.blank?

    dv = nil
    if nit.include?("-")
      parts = nit.split("-", 2)
      nit   = parts[0].strip
      dv    = parts[1]&.strip&.presence
    end

    [nit.presence, dv]
  end

  def to_nit_string(val)
    return nil if val.nil?
    s = val.to_s.strip
    # Roo puede devolver números como "1000017951.0" — limpiar el decimal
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
end
