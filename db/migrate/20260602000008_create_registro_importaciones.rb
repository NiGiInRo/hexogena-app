class CreateRegistroImportaciones < ActiveRecord::Migration[7.2]
  def change
    create_table :registro_importaciones do |t|
      t.references :periodo_fiscal, null: false, foreign_key: true
      t.string  :nombre_archivo, null: false
      t.string  :tipo,           null: false
      t.string  :estado,         null: false, default: "procesando"
      t.integer :total_filas,    default: 0
      t.integer :filas_procesadas, default: 0
      t.text    :errores

      t.timestamps
    end
  end
end
