class CreateErroresValidacion < ActiveRecord::Migration[7.2]
  def change
    create_table :errores_validacion do |t|
      t.references :reporte_exogena, null: false, foreign_key: true
      t.string :formato
      t.string :campo
      t.string :mensaje
      t.string :tercero_nit
      t.timestamps
    end
  end
end
