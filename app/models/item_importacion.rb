class ItemImportacion < ApplicationRecord
  self.table_name = "item_importaciones"

  belongs_to :registro_importacion
  belongs_to :tercero, optional: true
end
