class CreatePeriodosFiscales < ActiveRecord::Migration[7.2]
  def change
    create_table :periodos_fiscales do |t|
      t.references :empresa, null: false, foreign_key: true
      t.integer :anio, null: false
      t.string :estado, null: false, default: "borrador"

      t.timestamps
    end

    add_index :periodos_fiscales, [:empresa_id, :anio], unique: true
  end
end
