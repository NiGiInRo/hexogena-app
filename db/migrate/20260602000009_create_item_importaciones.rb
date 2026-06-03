class CreateItemImportaciones < ActiveRecord::Migration[7.2]
  def change
    create_table :item_importaciones do |t|
      t.references :registro_importacion, null: false,
                   foreign_key: { to_table: :registro_importaciones }
      t.references :tercero, foreign_key: true
      t.string :formato
      t.string :nit_raw
      t.jsonb  :valores, default: {}

      t.timestamps
    end
  end
end
