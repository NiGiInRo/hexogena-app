require "rails_helper"

RSpec.describe PeriodoFiscal, type: :model do
  subject(:periodo) { build(:periodo_fiscal) }

  describe "validations" do
    it { is_expected.to be_valid }

    describe "anio" do
      it "es requerido" do
        periodo.anio = nil
        expect(periodo).not_to be_valid
      end

      it "debe ser mayor a 2000" do
        periodo.anio = 2000
        expect(periodo).not_to be_valid
      end

      it "acepta años válidos" do
        periodo.anio = 2025
        expect(periodo).to be_valid
      end

      it "acepta el año máximo 2100" do
        periodo.anio = 2100
        expect(periodo).to be_valid
      end

      it "rechaza años mayores a 2100" do
        periodo.anio = 2101
        expect(periodo).not_to be_valid
      end

      it "es único por empresa" do
        empresa = create(:empresa)
        create(:periodo_fiscal, empresa: empresa, anio: 2025)
        duplicado = build(:periodo_fiscal, empresa: empresa, anio: 2025)
        expect(duplicado).not_to be_valid
        expect(duplicado.errors[:anio]).to include("ya existe para esta empresa")
      end

      it "permite el mismo año en distintas empresas" do
        create(:periodo_fiscal, anio: 2025)
        periodo.anio = 2025
        expect(periodo).to be_valid
      end
    end

    describe "estado" do
      it "es 'borrador' por defecto en un registro nuevo" do
        nuevo = PeriodoFiscal.new
        nuevo.valid?
        expect(nuevo.estado).to eq("borrador")
      end

      it "acepta todos los estados definidos" do
        %w[borrador listo enviado].each do |estado|
          periodo.estado = estado
          expect(periodo).to be_valid, "esperaba válido con estado=#{estado}"
        end
      end

      it "rechaza estados no definidos" do
        periodo.estado = "pendiente"
        expect(periodo).not_to be_valid
      end
    end
  end

  describe "asociaciones" do
    it "pertenece a una empresa" do
      expect(periodo.empresa).to be_a(Empresa)
    end
  end
end
