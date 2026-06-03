class AdjustTercerosIndex < ActiveRecord::Migration[7.2]
  def change
    change_column_null :terceros, :tipo_documento, true

    remove_index :terceros, name: "idx_terceros_empresa_tipo_nro"
    add_index :terceros, %i[empresa_id numero_identificacion],
              unique: true,
              name: "idx_terceros_empresa_nro"
  end
end
