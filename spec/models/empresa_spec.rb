require "rails_helper"

RSpec.describe Empresa, type: :model do
  subject(:empresa) { build(:empresa) }

  describe "validations" do
    it { is_expected.to be_valid }

    describe "nit" do
      it "es requerido" do
        empresa.nit = nil
        expect(empresa).not_to be_valid
        expect(empresa.errors[:nit]).to be_present
      end

      it "debe ser único" do
        create(:empresa, nit: "900123456")
        empresa.nit = "900123456"
        expect(empresa).not_to be_valid
      end

      it "rechaza caracteres no numéricos" do
        empresa.nit = "900-123"
        expect(empresa).not_to be_valid
      end

      it "acepta NIT de solo dígitos" do
        empresa.nit = "900123456"
        expect(empresa).to be_valid
      end
    end

    describe "razon_social" do
      it "es requerida" do
        empresa.razon_social = nil
        expect(empresa).not_to be_valid
      end
    end

    describe "tipo_informante" do
      it "es requerido" do
        empresa.tipo_informante = nil
        expect(empresa).not_to be_valid
      end

      it "acepta los cuatro valores definidos" do
        %w[1 2 3 4].each do |tipo|
          empresa.tipo_informante = tipo
          expect(empresa).to be_valid, "esperaba válido con tipo_informante=#{tipo}"
        end
      end

      it "rechaza valores fuera del catálogo" do
        empresa.tipo_informante = "99"
        expect(empresa).not_to be_valid
      end
    end

    describe "dv" do
      it "acepta un solo carácter" do
        empresa.dv = "5"
        expect(empresa).to be_valid
      end

      it "acepta vacío" do
        empresa.dv = ""
        expect(empresa).to be_valid
      end

      it "rechaza más de un carácter" do
        empresa.dv = "12"
        expect(empresa).not_to be_valid
      end
    end
  end

  describe "#nit_completo" do
    it "incluye DV cuando está presente" do
      empresa.nit = "900123456"
      empresa.dv = "7"
      expect(empresa.nit_completo).to eq("900123456-7")
    end

    it "retorna solo el NIT cuando no hay DV" do
      empresa.nit = "900123456"
      empresa.dv = ""
      expect(empresa.nit_completo).to eq("900123456")
    end
  end

  describe "#tipo_informante_label" do
    it "retorna la descripción del tipo" do
      empresa.tipo_informante = "1"
      expect(empresa.tipo_informante_label).to eq("Personas jurídicas y asimiladas")
    end

    it "retorna nil para tipo no existente" do
      empresa.tipo_informante = "99"
      expect(empresa.tipo_informante_label).to be_nil
    end
  end
end
