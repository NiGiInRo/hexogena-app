FactoryBot.define do
  factory :periodo_fiscal do
    association :empresa
    sequence(:anio) { |n| 2001 + (n % 99) }
    estado { "borrador" }
  end
end
