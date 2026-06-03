class TercerosController < ApplicationController
  before_action :set_empresa, only: %i[index]
  before_action :set_tercero, only: %i[show edit update]

  def index
    @terceros = @empresa.terceros
                        .includes(:municipio)
                        .order(:numero_identificacion)
    if params[:q].present?
      q = "%#{params[:q].strip}%"
      @terceros = @terceros.where(
        "numero_identificacion ILIKE :q OR razon_social ILIKE :q " \
        "OR primer_apellido ILIKE :q OR primer_nombre ILIKE :q",
        q: q
      )
    end
  end

  def show
    @empresa = @tercero.empresa
  end

  def edit
    @empresa = @tercero.empresa
    load_ubicacion_data
  end

  def update
    @empresa = @tercero.empresa
    if @tercero.update(tercero_params)
      redirect_to empresa_terceros_path(@empresa), notice: "Tercero actualizado."
    else
      load_ubicacion_data
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_empresa
    @empresa = Empresa.find(params[:empresa_id])
  end

  def set_tercero
    @tercero = Tercero.find(params[:id])
  end

  def load_ubicacion_data
    @departamentos = Departamento.order(:nombre)
    @paises        = Pais.order(:nombre)
  end

  def tercero_params
    params.require(:tercero).permit(
      :tipo_documento, :dv,
      :primer_apellido, :segundo_apellido, :primer_nombre, :otros_nombres,
      :razon_social, :direccion,
      :codigo_departamento, :codigo_municipio,
      :pais_residencia, :email
    )
  end
end
