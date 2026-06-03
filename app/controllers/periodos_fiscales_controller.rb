class PeriodosFiscalesController < ApplicationController
  before_action :set_empresa, only: [:index, :new, :create]
  before_action :set_periodo_fiscal, only: [:show, :edit, :update, :destroy]

  def index
    @periodos_fiscales = @empresa.periodos_fiscales.order(anio: :desc)
  end

  def show
  end

  def new
    @periodo_fiscal = @empresa.periodos_fiscales.build
  end

  def edit
  end

  def create
    @periodo_fiscal = @empresa.periodos_fiscales.build(periodo_fiscal_params)
    if @periodo_fiscal.save
      redirect_to @empresa, notice: "Período fiscal #{@periodo_fiscal.anio} creado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @periodo_fiscal.update(periodo_fiscal_params)
      redirect_to @empresa, notice: "Período fiscal actualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @periodo_fiscal.destroy
    redirect_to @empresa, notice: "Período fiscal eliminado."
  end

  private

  def set_empresa
    @empresa = Empresa.find(params[:empresa_id])
  end

  def set_periodo_fiscal
    @periodo_fiscal = PeriodoFiscal.find(params[:id])
    @empresa = @periodo_fiscal.empresa
  end

  def periodo_fiscal_params
    params.require(:periodo_fiscal).permit(:anio, :estado)
  end
end
