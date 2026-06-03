class CreateMapeoConceptos < ActiveRecord::Migration[7.2]
  def change
    create_table :mapeo_conceptos do |t|
      t.references :empresa, null: false, foreign_key: true
      t.string :cuenta_contable, null: false
      t.string :formato
      t.string :columna_valor
      t.string :campo_movimiento

      t.timestamps
    end

    add_index :mapeo_conceptos, %i[empresa_id cuenta_contable], unique: true
  end
end
