FactoryBot.define do
  factory :empresa do
    sequence(:nit) { |n| "9001#{n.to_s.rjust(5, '0')}" }
    dv { "7" }
    razon_social { Faker::Company.name }
    tipo_informante { "1" }
    formatos_activos { %w[1001 1007] }
  end
end
