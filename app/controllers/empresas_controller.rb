class EmpresasController < ApplicationController
  before_action :set_empresa, only: [:show, :edit, :update, :destroy]

  def index
    @empresas = Empresa.order(:razon_social)
  end

  def show
    @periodos_fiscales = @empresa.periodos_fiscales.order(anio: :desc)
  end

  def new
    @empresa = Empresa.new
  end

  def edit
  end

  def create
    @empresa = Empresa.new(empresa_params)
    if @empresa.save
      redirect_to @empresa, notice: "Empresa creada exitosamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @empresa.update(empresa_params)
      redirect_to @empresa, notice: "Empresa actualizada exitosamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @empresa.destroy
    redirect_to empresas_url, notice: "Empresa eliminada."
  end

  private

  def set_empresa
    @empresa = Empresa.find(params[:id])
  end

  def empresa_params
    p = params.require(:empresa).permit(
      :nit, :dv, :razon_social, :tipo_informante, formatos_activos: []
    )
    p[:formatos_activos] = Array(p[:formatos_activos]).reject(&:blank?)
    p
  end
end
