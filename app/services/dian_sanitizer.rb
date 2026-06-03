module DianSanitizer
  # Tabla de transliteración: diacríticos → ASCII
  TRANSLITERATIONS = {
    "á" => "A", "à" => "A", "â" => "A", "ä" => "A", "ã" => "A",
    "é" => "E", "è" => "E", "ê" => "E", "ë" => "E",
    "í" => "I", "ì" => "I", "î" => "I", "ï" => "I",
    "ó" => "O", "ò" => "O", "ô" => "O", "ö" => "O", "õ" => "O",
    "ú" => "U", "ù" => "U", "û" => "U", "ü" => "U",
    "ñ" => "N",
    "Á" => "A", "À" => "A", "Â" => "A", "Ä" => "A", "Ã" => "A",
    "É" => "E", "È" => "E", "Ê" => "E", "Ë" => "E",
    "Í" => "I", "Ì" => "I", "Î" => "I", "Ï" => "I",
    "Ó" => "O", "Ò" => "O", "Ô" => "O", "Ö" => "O", "Õ" => "O",
    "Ú" => "U", "Ù" => "U", "Û" => "U", "Ü" => "U",
    "Ñ" => "N",
    "ç" => "C", "Ç" => "C"
  }.freeze

  # Mapeo completo a código numérico DIAN:
  #   códigos Siesa (N/C/X) + códigos del modelo Tercero (CC/NIT/…)
  TIPOS_DIAN = {
    # Siesa
    "N"       => "31",
    "C"       => "13",
    "X"       => "42",
    # Rails model
    "CC"      => "13",
    "NIT"     => "31",
    "CE"      => "22",
    "PA"      => "41",
    "TE"      => "21",
    "NIT_E"   => "50",
    "FID"     => "31",
    "SIN_NIT" => "0"
  }.freeze

  # ---------------------------------------------------------------------------
  # Número de identificación: solo dígitos, sin guiones ni puntos
  #   "1000017951-5"  → "1000017951"
  #   "900.123.456"   → "900123456"
  # ---------------------------------------------------------------------------
  def self.nit(val)
    return nil if val.nil?
    s = val.to_s.strip
    # Si tiene guión (ej. "1000017951-5"), tomar solo la parte antes del guión
    s = s.split("-").first.to_s if s.include?("-")
    result = s.gsub(/[^0-9]/, "")
    result.presence
  end

  # ---------------------------------------------------------------------------
  # Dígito de verificación: un solo dígito numérico, strip
  #   "5  " → "5"   |   nil → nil   |   "" → nil   |   "ab" → nil
  # ---------------------------------------------------------------------------
  def self.dv(val)
    return nil if val.nil?
    s = val.to_s.strip
    s.match?(/\A\d\z/) ? s : nil
  end

  # ---------------------------------------------------------------------------
  # Tipo de documento → código numérico DIAN
  #   Acepta código Siesa ("N", "C", "X") o código del modelo ("CC", "NIT", …)
  #   o un código numérico ya correcto ("31", "13").
  # ---------------------------------------------------------------------------
  def self.tipo_documento(val)
    return nil if val.nil?
    key = val.to_s.strip.upcase
    TIPOS_DIAN[key] || (key.match?(/\A\d+\z/) ? key : nil)
  end

  # ---------------------------------------------------------------------------
  # Nombres y razón social:
  #   - MAYÚSCULAS, sin tildes, caracteres válidos: letras A-Z, dígitos, espacio,
  #     guión, punto, coma, barra, #, &
  #   - Espacios múltiples → uno solo
  # ---------------------------------------------------------------------------
  def self.nombre(val)
    return nil if val.nil?
    s = transliterar(val.to_s)
    s = s.upcase
    s = s.gsub(/[^A-Z0-9 \-.,"\/&#]/, " ")
    s = s.squeeze(" ").strip
    s.presence
  end

  # ---------------------------------------------------------------------------
  # Dirección: MAYÚSCULAS, sin tildes, strip
  # ---------------------------------------------------------------------------
  def self.direccion(val)
    return nil if val.nil?
    s = transliterar(val.to_s)
    s.upcase.strip.presence
  end

  # ---------------------------------------------------------------------------
  # Valor monetario → entero redondeado
  #   nil → 0   |   1_500_000.75 → 1500001   |   "1.500.000" → 1500000
  # ---------------------------------------------------------------------------
  def self.valor(val)
    return 0 if val.nil?
    if val.is_a?(String)
      # Eliminar puntos de miles, convertir coma decimal
      val = val.gsub(/\.(?=\d{3})/, "").gsub(",", ".")
    end
    val.to_f.round
  end

  # ---------------------------------------------------------------------------
  # Código de departamento: 2 dígitos con pad izquierdo
  #   "5"  → "05"   |   "11" → "11"   |   "BL" → nil   |   nil → nil
  # ---------------------------------------------------------------------------
  def self.codigo_departamento(val)
    return nil if val.nil?
    s = val.to_s.strip
    return nil unless s.match?(/\A\d+\z/)
    s.rjust(2, "0")
  end

  # ---------------------------------------------------------------------------
  # Código de municipio DIAN: depto 2 dígitos + ciudad 3 dígitos
  #   ("11", "001") → "11001"
  #   ("5",  "1")   → "05001"
  #   ("BL", "BOL") → nil
  # ---------------------------------------------------------------------------
  def self.codigo_municipio(depto, ciudad)
    d = codigo_departamento(depto)
    return nil if d.nil? || ciudad.nil?
    c = ciudad.to_s.strip
    return nil unless c.match?(/\A\d+\z/)
    "#{d}#{c.rjust(3, "0")}"
  end

  # ---------------------------------------------------------------------------
  private_class_method def self.transliterar(str)
    str.chars.map { |c| TRANSLITERATIONS[c] || c }.join
  end
end
