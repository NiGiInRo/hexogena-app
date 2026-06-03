class MunicipiosController < ApplicationController
  def index
    municipios = Municipio.where(codigo_departamento: params[:codigo_departamento])
                          .order(:nombre)
                          .select(:codigo, :nombre)
    render json: municipios
  end
end
