class MapeosController < ApplicationController
  before_action :set_periodo_fiscal

  def mapeo
    @empresa = @periodo_fiscal.empresa
    @auxiliares_con_info = auxiliares_con_info
    @mapeos = MapeoConcepto.where(empresa: @empresa).index_by(&:cuenta_auxiliar)
    @periodo_anterior = @empresa.periodos_fiscales
                                .where("anio < ?", @periodo_fiscal.anio)
                                .order(anio: :desc).first
  end

  def actualizar_mapeo
    empresa = @periodo_fiscal.empresa

    (params[:mapeos] || {}).each do |auxiliar, attrs|
      if attrs[:formato].blank?
        MapeoConcepto.find_by(empresa: empresa, cuenta_auxiliar: auxiliar)&.destroy
      else
        mapeo = MapeoConcepto.find_or_initialize_by(empresa: empresa, cuenta_auxiliar: auxiliar)
        mapeo.update!(
          formato:          attrs[:formato],
          concepto_dian:    attrs[:concepto_dian].presence,
          columna_valor:    attrs[:columna_valor].presence,
          campo_movimiento: attrs[:campo_movimiento].presence
        )
      end
    end

    redirect_to mapeo_periodo_fiscal_path(@periodo_fiscal), notice: "Mapeo guardado correctamente."
  end

  private

  def set_periodo_fiscal
    @periodo_fiscal = PeriodoFiscal.find(params[:id])
  end

  # Devuelve array de { auxiliar:, cuenta:, desc_auxiliar:, conteo: }
  # agrupado por cuenta auxiliar (8 dígitos)
  def auxiliares_con_info
    rows = ItemImportacion
             .joins(:registro_importacion)
             .where(registro_importaciones: { periodo_fiscal_id: @periodo_fiscal.id })
             .where("item_importaciones.valores->>'auxiliar' IS NOT NULL")
             .group(
               "item_importaciones.valores->>'auxiliar'",
               "item_importaciones.valores->>'cuenta'",
               "item_importaciones.valores->>'desc_auxiliar'"
             )
             .count

    rows
      .map do |(auxiliar, cuenta, desc), conteo|
        { auxiliar: auxiliar, cuenta: cuenta, desc_auxiliar: desc, conteo: conteo }
      end
      .reject { |r| r[:auxiliar].blank? }
      .sort_by { |r| r[:auxiliar] }
  end
end
