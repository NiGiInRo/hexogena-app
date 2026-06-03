class Municipio < ApplicationRecord
  self.primary_key = "codigo"

  belongs_to :departamento, foreign_key: :codigo_departamento, primary_key: :codigo

  validates :codigo, presence: true, uniqueness: true
  validates :nombre, presence: true
  validates :codigo_departamento, presence: true
end
