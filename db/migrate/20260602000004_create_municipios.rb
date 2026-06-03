class CreateMunicipios < ActiveRecord::Migration[7.2]
  def change
    create_table :municipios, id: false do |t|
      t.string :codigo, null: false
      t.string :nombre, null: false
      t.string :codigo_departamento, null: false
    end

    execute "ALTER TABLE municipios ADD PRIMARY KEY (codigo)"
    add_foreign_key :municipios, :departamentos, column: :codigo_departamento, primary_key: :codigo
    add_index :municipios, :codigo_departamento
  end
end
