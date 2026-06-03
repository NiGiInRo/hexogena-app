class Empresa < ApplicationRecord
  TIPOS_INFORMANTE = {
    "1" => "Personas jurídicas y asimiladas",
    "2" => "Personas naturales y asimiladas",
    "3" => "Grandes contribuyentes",
    "4" => "Personas jurídicas autorretenedoras"
  }.freeze

  FORMATOS_DISPONIBLES = %w[1001 1003 1005 1006 1007 1008 1009 1010 1011 1012 2276].freeze

  has_many :periodos_fiscales, class_name: "PeriodoFiscal", dependent: :destroy
  has_many :terceros, dependent: :destroy
  has_many :mapeo_conceptos, class_name: "MapeoConcepto", dependent: :destroy

  validates :nit, presence: true, uniqueness: true,
                  format: { with: /\A\d{1,15}\z/, message: "solo permite dígitos (máx. 15)" }
  validates :dv, length: { maximum: 1 }, allow_blank: true
  validates :razon_social, presence: true
  validates :tipo_informante, presence: true, inclusion: { in: TIPOS_INFORMANTE.keys }

  def tipo_informante_label
    TIPOS_INFORMANTE[tipo_informante]
  end

  def nit_completo
    dv.present? ? "#{nit}-#{dv}" : nit
  end
end
