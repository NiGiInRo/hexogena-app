class CreateTerceros < ActiveRecord::Migration[7.2]
  def change
    create_table :terceros do |t|
      t.references :empresa, null: false, foreign_key: true
      t.string :tipo_documento, null: false
      t.string :numero_identificacion, null: false
      t.string :dv, limit: 1
      t.string :primer_apellido
      t.string :segundo_apellido
      t.string :primer_nombre
      t.string :otros_nombres
      t.string :razon_social
      t.string :direccion
      t.string :codigo_departamento
      t.string :codigo_municipio
      t.string :pais_residencia, default: "169"
      t.string :email

      t.timestamps
    end

    add_index :terceros,
              %i[empresa_id tipo_documento numero_identificacion],
              unique: true,
              name: "idx_terceros_empresa_tipo_nro"

    add_foreign_key :terceros, :departamentos, column: :codigo_departamento, primary_key: :codigo
    add_foreign_key :terceros, :municipios,    column: :codigo_municipio,    primary_key: :codigo
  end
end
