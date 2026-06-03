class CreatePaises < ActiveRecord::Migration[7.2]
  def change
    create_table :paises, id: false do |t|
      t.string :codigo, null: false
      t.string :nombre, null: false
    end

    execute "ALTER TABLE paises ADD PRIMARY KEY (codigo)"
  end
end
