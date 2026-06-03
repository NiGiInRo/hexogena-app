class UpdateMapeoConceptosToAuxiliar < ActiveRecord::Migration[7.2]
  def up
    # Los mapeos a 4 dígitos son incorrectos — borrar todos
    execute "DELETE FROM mapeo_conceptos"

    # Eliminar índice antiguo
    remove_index :mapeo_conceptos,
                 name: "index_mapeo_conceptos_on_empresa_id_and_cuenta_contable"

    # Renombrar columna
    rename_column :mapeo_conceptos, :cuenta_contable, :cuenta_auxiliar

    # Agregar concepto DIAN
    add_column :mapeo_conceptos, :concepto_dian, :string

    # Nuevo índice único
    add_index :mapeo_conceptos, %i[empresa_id cuenta_auxiliar],
              unique: true,
              name: "index_mapeo_conceptos_on_empresa_id_and_cuenta_auxiliar"
  end

  def down
    remove_index :mapeo_conceptos,
                 name: "index_mapeo_conceptos_on_empresa_id_and_cuenta_auxiliar"
    remove_column :mapeo_conceptos, :concepto_dian
    rename_column :mapeo_conceptos, :cuenta_auxiliar, :cuenta_contable
    add_index :mapeo_conceptos, %i[empresa_id cuenta_contable],
              unique: true,
              name: "index_mapeo_conceptos_on_empresa_id_and_cuenta_contable"
  end
end
