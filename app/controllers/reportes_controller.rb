class ReportesController < ApplicationController
  before_action :set_periodo_fiscal

  def validar
    @resultados = ValidadorReporteService.new(@periodo_fiscal).call
    @tiene_errores_bloqueantes = @resultados[:errores].any?
    @tiene_advertencias        = @resultados[:advertencias].any?
  end

  def reporte
    @reporte = @periodo_fiscal.reporte_exogena
  end

  def generar_reporte
    @periodo_fiscal.reporte_exogena&.destroy

    reporte = ReporteExogena.create!(
      periodo_fiscal: @periodo_fiscal,
      estado: "generando"
    )

    GeneradorReporteService.new(@periodo_fiscal, reporte).call

    redirect_to reporte_periodo_fiscal_path(@periodo_fiscal),
                notice: "Reporte generado correctamente."
  rescue => e
    redirect_to reporte_periodo_fiscal_path(@periodo_fiscal),
                alert: "Error al generar el reporte: #{e.message}"
  end

  def descargar_reporte
    reporte = @periodo_fiscal.reporte_exogena

    if reporte&.archivo_path.present?
      full_path = Rails.root.join(reporte.archivo_path)
      if File.exist?(full_path)
        send_file full_path.to_s,
                  filename: File.basename(reporte.archivo_path),
                  type: "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                  disposition: "attachment"
        return
      end
    end

    redirect_to reporte_periodo_fiscal_path(@periodo_fiscal),
                alert: "Archivo no disponible. Regenera el reporte."
  end

  private

  def set_periodo_fiscal
    @periodo_fiscal = PeriodoFiscal.find(params[:id])
    @empresa = @periodo_fiscal.empresa
  end
end
