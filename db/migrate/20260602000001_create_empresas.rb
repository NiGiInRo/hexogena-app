class CreateEmpresas < ActiveRecord::Migration[7.2]
  def change
    create_table :empresas do |t|
      t.string :nit, null: false
      t.string :dv, limit: 1
      t.string :razon_social, null: false
      t.string :tipo_informante, null: false
      t.string :formatos_activos, array: true, default: []

      t.timestamps
    end

    add_index :empresas, :nit, unique: true
  end
end
