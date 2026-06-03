class CreateReporteExogenas < ActiveRecord::Migration[7.2]
  def change
    create_table :reporte_exogenas do |t|
      t.references :periodo_fiscal, null: false, foreign_key: true
      t.string :estado, null: false, default: "generando"
      t.string :archivo_path
      t.datetime :generado_en
      t.timestamps
    end
  end
end
