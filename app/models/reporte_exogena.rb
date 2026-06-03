class ReporteExogena < ApplicationRecord
  self.table_name = "reporte_exogenas"

  ESTADOS = %w[generando listo con_errores].freeze

  belongs_to :periodo_fiscal
  has_many :errores_validacion, class_name: "ErrorValidacion", dependent: :destroy

  validates :estado, inclusion: { in: ESTADOS }

  def listo?   = estado == "listo"
  def errores? = estado == "con_errores"
end
