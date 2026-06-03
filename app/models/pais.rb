class Pais < ApplicationRecord
  self.primary_key = "codigo"
  self.table_name = "paises"

  validates :codigo, presence: true, uniqueness: true
  validates :nombre, presence: true
end
