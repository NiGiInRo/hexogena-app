class Tercero < ApplicationRecord
  TIPOS_DOCUMENTO = %w[CC NIT CE PA TE NIT_E FID SIN_NIT].freeze
  TIPOS_JURIDICA  = %w[NIT NIT_E FID].freeze

  belongs_to :empresa
  belongs_to :departamento, foreign_key: :codigo_departamento, primary_key: :codigo, optional: true
  belongs_to :municipio,    foreign_key: :codigo_municipio,    primary_key: :codigo, optional: true
  belongs_to :pais,         foreign_key: :pais_residencia,     primary_key: :codigo, optional: true

  validates :numero_identificacion, presence: true
  validates :numero_identificacion,
            uniqueness: { scope: :empresa_id,
                          message: "ya existe en esta empresa" }
  validates :tipo_documento,
            inclusion: { in: TIPOS_DOCUMENTO, message: "no es válido" },
            allow_blank: true
  validates :razon_social, presence: true, if: :persona_juridica?

  def persona_juridica?
    TIPOS_JURIDICA.include?(tipo_documento)
  end

  def persona_natural?
    tipo_documento.present? && !persona_juridica?
  end

  def nombre_para_mostrar
    if persona_juridica?
      razon_social.to_s
    else
      [primer_nombre, otros_nombres, primer_apellido, segundo_apellido].compact_blank.join(" ")
    end
  end

  def identificacion_completa
    dv.present? ? "#{numero_identificacion}-#{dv}" : numero_identificacion
  end

  def datos_incompletos_dian?
    tipo_documento.blank? || direccion.blank? || codigo_municipio.blank?
  end

  def campos_faltantes_dian
    faltantes = []
    faltantes << "tipo de documento" if tipo_documento.blank?
    faltantes << "dirección"         if direccion.blank?
    faltantes << "municipio"         if codigo_municipio.blank?
    faltantes
  end
end
