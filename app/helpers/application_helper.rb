module ApplicationHelper
  ETIQUETAS_CATEGORIA = {
    "tercero_sin_tipo_doc"   => "Sin tipo doc.",
    "nit_invalido"           => "NIT inválido",
    "tercero_sin_direccion"  => "Sin dirección",
    "tercero_sin_municipio"  => "Sin municipio",
    "tercero_sin_departamento" => "Sin dpto.",
    "valores_cero_2276"      => "Valores en cero",
    "cuentas_sin_mapeo"      => "Sin mapeo"
  }.freeze

  def etiqueta_categoria(categoria)
    ETIQUETAS_CATEGORIA.fetch(categoria, categoria.to_s.humanize)
  end
end
