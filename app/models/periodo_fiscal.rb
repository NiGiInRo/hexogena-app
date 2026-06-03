class PeriodoFiscal < ApplicationRecord
  self.table_name = "periodos_fiscales"

  ESTADOS = %w[borrador listo enviado].freeze

  belongs_to :empresa
  has_many :registro_importaciones, class_name: "RegistroImportacion", dependent: :destroy
  has_one :reporte_exogena, dependent: :destroy

  validates :anio, presence: true,
                   numericality: { only_integer: true, greater_than: 2000, less_than_or_equal_to: 2100 }
  validates :estado, presence: true, inclusion: { in: ESTADOS }
  validates :anio, uniqueness: { scope: :empresa_id, message: "ya existe para esta empresa" }

  before_validation :set_default_estado, on: :create

  private

  def set_default_estado
    self.estado ||= "borrador"
  end
end
