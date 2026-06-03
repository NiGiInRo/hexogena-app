class CreateDepartamentos < ActiveRecord::Migration[7.2]
  def change
    create_table :departamentos, id: false do |t|
      t.string :codigo, null: false
      t.string :nombre, null: false
    end

    execute "ALTER TABLE departamentos ADD PRIMARY KEY (codigo)"
  end
end
