class Departamento < ApplicationRecord
  self.primary_key = "codigo"

  has_many :municipios, foreign_key: :codigo_departamento, primary_key: :codigo

  validates :codigo, presence: true, uniqueness: true
  validates :nombre, presence: true
end
