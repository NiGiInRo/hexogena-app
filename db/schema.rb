# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_06_02_000013) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "departamentos", primary_key: "codigo", id: :string, force: :cascade do |t|
    t.string "nombre", null: false
  end

  create_table "empresas", force: :cascade do |t|
    t.string "nit", null: false
    t.string "dv", limit: 1
    t.string "razon_social", null: false
    t.string "tipo_informante", null: false
    t.string "formatos_activos", default: [], array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["nit"], name: "index_empresas_on_nit", unique: true
  end

  create_table "errores_validacion", force: :cascade do |t|
    t.bigint "reporte_exogena_id", null: false
    t.string "formato"
    t.string "campo"
    t.string "mensaje"
    t.string "tercero_nit"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["reporte_exogena_id"], name: "index_errores_validacion_on_reporte_exogena_id"
  end

  create_table "item_importaciones", force: :cascade do |t|
    t.bigint "registro_importacion_id", null: false
    t.bigint "tercero_id"
    t.string "formato"
    t.string "nit_raw"
    t.jsonb "valores", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["registro_importacion_id"], name: "index_item_importaciones_on_registro_importacion_id"
    t.index ["tercero_id"], name: "index_item_importaciones_on_tercero_id"
  end

  create_table "mapeo_conceptos", force: :cascade do |t|
    t.bigint "empresa_id", null: false
    t.string "cuenta_auxiliar", null: false
    t.string "formato"
    t.string "columna_valor"
    t.string "campo_movimiento"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "concepto_dian"
    t.index ["empresa_id", "cuenta_auxiliar"], name: "index_mapeo_conceptos_on_empresa_id_and_cuenta_auxiliar", unique: true
    t.index ["empresa_id"], name: "index_mapeo_conceptos_on_empresa_id"
  end

  create_table "municipios", primary_key: "codigo", id: :string, force: :cascade do |t|
    t.string "nombre", null: false
    t.string "codigo_departamento", null: false
    t.index ["codigo_departamento"], name: "index_municipios_on_codigo_departamento"
  end

  create_table "paises", primary_key: "codigo", id: :string, force: :cascade do |t|
    t.string "nombre", null: false
  end

  create_table "periodos_fiscales", force: :cascade do |t|
    t.bigint "empresa_id", null: false
    t.integer "anio", null: false
    t.string "estado", default: "borrador", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["empresa_id", "anio"], name: "index_periodos_fiscales_on_empresa_id_and_anio", unique: true
    t.index ["empresa_id"], name: "index_periodos_fiscales_on_empresa_id"
  end

  create_table "registro_importaciones", force: :cascade do |t|
    t.bigint "periodo_fiscal_id", null: false
    t.string "nombre_archivo", null: false
    t.string "tipo", null: false
    t.string "estado", default: "procesando", null: false
    t.integer "total_filas", default: 0
    t.integer "filas_procesadas", default: 0
    t.text "errores"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["periodo_fiscal_id"], name: "index_registro_importaciones_on_periodo_fiscal_id"
  end

  create_table "reporte_exogenas", force: :cascade do |t|
    t.bigint "periodo_fiscal_id", null: false
    t.string "estado", default: "generando", null: false
    t.string "archivo_path"
    t.datetime "generado_en"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["periodo_fiscal_id"], name: "index_reporte_exogenas_on_periodo_fiscal_id"
  end

  create_table "terceros", force: :cascade do |t|
    t.bigint "empresa_id", null: false
    t.string "tipo_documento"
    t.string "numero_identificacion", null: false
    t.string "dv", limit: 1
    t.string "primer_apellido"
    t.string "segundo_apellido"
    t.string "primer_nombre"
    t.string "otros_nombres"
    t.string "razon_social"
    t.string "direccion"
    t.string "codigo_departamento"
    t.string "codigo_municipio"
    t.string "pais_residencia", default: "169"
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["empresa_id", "numero_identificacion"], name: "idx_terceros_empresa_nro", unique: true
    t.index ["empresa_id"], name: "index_terceros_on_empresa_id"
  end

  add_foreign_key "errores_validacion", "reporte_exogenas"
  add_foreign_key "item_importaciones", "registro_importaciones"
  add_foreign_key "item_importaciones", "terceros"
  add_foreign_key "mapeo_conceptos", "empresas"
  add_foreign_key "municipios", "departamentos", column: "codigo_departamento", primary_key: "codigo"
  add_foreign_key "periodos_fiscales", "empresas"
  add_foreign_key "registro_importaciones", "periodos_fiscales"
  add_foreign_key "reporte_exogenas", "periodos_fiscales"
  add_foreign_key "terceros", "departamentos", column: "codigo_departamento", primary_key: "codigo"
  add_foreign_key "terceros", "empresas"
  add_foreign_key "terceros", "municipios", column: "codigo_municipio", primary_key: "codigo"
end
