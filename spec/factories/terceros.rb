FactoryBot.define do
  factory :tercero do
    association :empresa
    tipo_documento { "CC" }
    sequence(:numero_identificacion) { |n| "10000#{n}" }
    primer_nombre   { "Juan" }
    primer_apellido { "García" }
    pais_residencia { "169" }

    trait :juridica do
      tipo_documento { "NIT" }
      primer_nombre   { nil }
      primer_apellido { nil }
      razon_social    { "Empresa Ejemplo S.A.S." }
    end

    trait :incompleto do
      tipo_documento   { nil }
      direccion        { nil }
      codigo_municipio { nil }
    end
  end
end
