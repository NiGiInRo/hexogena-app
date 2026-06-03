class RegistroImportacion < ApplicationRecord
  self.table_name = "registro_importaciones"

  TIPOS   = %w[terceros movimientos].freeze
  ESTADOS = %w[procesando completado con_errores].freeze

  belongs_to :periodo_fiscal
  has_many :item_importaciones, class_name: "ItemImportacion", dependent: :destroy

  validates :nombre_archivo, presence: true
  validates :tipo,   inclusion: { in: TIPOS }
  validates :estado, inclusion: { in: ESTADOS }
end
