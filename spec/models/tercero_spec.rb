require "rails_helper"

RSpec.describe Tercero, type: :model do
  subject(:tercero) { build(:tercero) }

  describe "validaciones" do
    it "es válido con atributos mínimos (número de identificación)" do
      expect(tercero).to be_valid
    end

    it "requiere numero_identificacion" do
      tercero.numero_identificacion = nil
      expect(tercero).not_to be_valid
      expect(tercero.errors[:numero_identificacion]).to be_present
    end

    it "es único por empresa + numero_identificacion" do
      empresa = create(:empresa)
      create(:tercero, empresa: empresa, numero_identificacion: "123456")
      duplicado = build(:tercero, empresa: empresa, numero_identificacion: "123456")
      expect(duplicado).not_to be_valid
      expect(duplicado.errors[:numero_identificacion]).to be_present
    end

    it "permite el mismo número en empresas distintas" do
      create(:tercero, numero_identificacion: "123456")
      otro = build(:tercero, numero_identificacion: "123456")
      expect(otro).to be_valid
    end

    it "acepta tipo_documento en blanco (viene vacío del Siesa)" do
      tercero.tipo_documento = nil
      expect(tercero).to be_valid
    end

    it "rechaza tipo_documento con valor fuera del catálogo" do
      tercero.tipo_documento = "OTRO"
      expect(tercero).not_to be_valid
      expect(tercero.errors[:tipo_documento]).to be_present
    end

    context "persona jurídica (NIT)" do
      subject(:juridica) { build(:tercero, :juridica) }

      it "es válida con razón social" do
        expect(juridica).to be_valid
      end

      it "requiere razon_social" do
        juridica.razon_social = nil
        expect(juridica).not_to be_valid
        expect(juridica.errors[:razon_social]).to be_present
      end
    end
  end

  describe "#persona_juridica?" do
    it "devuelve true para NIT" do
      tercero.tipo_documento = "NIT"
      expect(tercero.persona_juridica?).to be true
    end

    it "devuelve false para CC" do
      tercero.tipo_documento = "CC"
      expect(tercero.persona_juridica?).to be false
    end

    it "devuelve false cuando tipo_documento es nil" do
      tercero.tipo_documento = nil
      expect(tercero.persona_juridica?).to be false
    end
  end

  describe "#datos_incompletos_dian?" do
    it "devuelve false cuando tiene todos los datos" do
      tercero.tipo_documento   = "CC"
      tercero.direccion        = "Calle 1"
      tercero.codigo_municipio = "05001"
      expect(tercero.datos_incompletos_dian?).to be false
    end

    it "devuelve true cuando falta tipo_documento" do
      tercero.tipo_documento   = nil
      tercero.direccion        = "Calle 1"
      tercero.codigo_municipio = "05001"
      expect(tercero.datos_incompletos_dian?).to be true
    end

    it "devuelve true cuando falta dirección" do
      tercero.tipo_documento   = "CC"
      tercero.direccion        = nil
      tercero.codigo_municipio = "05001"
      expect(tercero.datos_incompletos_dian?).to be true
    end

    it "devuelve true cuando falta municipio" do
      tercero.tipo_documento   = "CC"
      tercero.direccion        = "Calle 1"
      tercero.codigo_municipio = nil
      expect(tercero.datos_incompletos_dian?).to be true
    end
  end

  describe "#campos_faltantes_dian" do
    it "lista los campos que faltan" do
      tercero.tipo_documento   = nil
      tercero.direccion        = nil
      tercero.codigo_municipio = nil
      expect(tercero.campos_faltantes_dian).to contain_exactly(
        "tipo de documento", "dirección", "municipio"
      )
    end

    it "devuelve array vacío cuando todo está completo" do
      tercero.tipo_documento   = "CC"
      tercero.direccion        = "Calle 1"
      tercero.codigo_municipio = "05001"
      expect(tercero.campos_faltantes_dian).to be_empty
    end
  end

  describe "#nombre_para_mostrar" do
    it "muestra razón social para jurídica" do
      t = build(:tercero, :juridica)
      expect(t.nombre_para_mostrar).to eq("Empresa Ejemplo S.A.S.")
    end

    it "muestra nombre completo para natural" do
      t = build(:tercero, primer_nombre: "Ana", primer_apellido: "Ruiz",
                          otros_nombres: nil, segundo_apellido: nil)
      expect(t.nombre_para_mostrar).to eq("Ana Ruiz")
    end
  end

  describe "#identificacion_completa" do
    it "incluye DV cuando está presente" do
      tercero.numero_identificacion = "900123456"
      tercero.dv = "1"
      expect(tercero.identificacion_completa).to eq("900123456-1")
    end

    it "omite DV cuando no está presente" do
      tercero.numero_identificacion = "12345678"
      tercero.dv = nil
      expect(tercero.identificacion_completa).to eq("12345678")
    end
  end
end
