class ErrorValidacion < ApplicationRecord
  self.table_name = "errores_validacion"

  belongs_to :reporte_exogena
end
