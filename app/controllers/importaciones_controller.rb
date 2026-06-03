class ImportacionesController < ApplicationController
  before_action :set_periodo_fiscal

  def importar
    @registros = @periodo_fiscal.registro_importaciones.order(created_at: :desc)
  end

  def importar_terceros
    file = params[:archivo]
    if file.blank?
      redirect_to importar_periodo_fiscal_path(@periodo_fiscal), alert: "Selecciona un archivo Excel." and return
    end

    resultado = SiesaTercerosImportService.new(file, @periodo_fiscal).call
    msg = "Terceros: #{resultado[:creados]} creados, #{resultado[:actualizados]} actualizados"
    msg += ", #{resultado[:errores].size} errores" if resultado[:errores].any?

    redirect_to importar_periodo_fiscal_path(@periodo_fiscal), notice: msg
  end

  def importar_movimientos
    file = params[:archivo]
    if file.blank?
      redirect_to importar_periodo_fiscal_path(@periodo_fiscal), alert: "Selecciona un archivo Excel." and return
    end

    resultado = SiesaMovimientosImportService.new(file, @periodo_fiscal).call
    msg = "Movimientos: #{resultado[:importadas]} filas importadas"
    msg += ", #{resultado[:terceros_nuevos]} terceros nuevos sin datos completos" if resultado[:terceros_nuevos] > 0
    msg += ", #{resultado[:errores].size} errores" if resultado[:errores].any?

    redirect_to importar_periodo_fiscal_path(@periodo_fiscal), notice: msg
  end

  private

  def set_periodo_fiscal
    @periodo_fiscal = PeriodoFiscal.find(params[:id])
    @empresa = @periodo_fiscal.empresa
  end
end
