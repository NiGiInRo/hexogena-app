require "rails_helper"

RSpec.describe DianSanitizer do
  describe ".nit" do
    it "elimina guion del NIT con DV" do
      expect(described_class.nit("1000017951-5")).to eq "1000017951"
    end

    it "elimina puntos separadores de miles" do
      expect(described_class.nit("900.123.456")).to eq "900123456"
    end

    it "hace strip de espacios" do
      expect(described_class.nit("  900123456  ")).to eq "900123456"
    end

    it "devuelve nil si nil" do
      expect(described_class.nit(nil)).to be_nil
    end

    it "devuelve nil si vacio" do
      expect(described_class.nit("")).to be_nil
    end

    it "devuelve nil si solo guion" do
      expect(described_class.nit("-")).to be_nil
    end

    it "pasa digitos limpios sin modificar" do
      expect(described_class.nit("860002964")).to eq "860002964"
    end

    it "acepta entero y lo convierte a string" do
      expect(described_class.nit(860002964)).to eq "860002964"
    end
  end

  describe ".dv" do
    it "hace strip al digito" do
      expect(described_class.dv("5  ")).to eq "5"
    end

    it "devuelve nil si nil" do
      expect(described_class.dv(nil)).to be_nil
    end

    it "devuelve nil si vacio" do
      expect(described_class.dv("")).to be_nil
    end

    it "devuelve nil si no es digito" do
      expect(described_class.dv("ab")).to be_nil
    end

    it "devuelve nil si tiene mas de un digito" do
      expect(described_class.dv("12")).to be_nil
    end

    it "pasa digito 0" do
      expect(described_class.dv("0")).to eq "0"
    end

    it "pasa digito 9" do
      expect(described_class.dv("9")).to eq "9"
    end
  end

  describe ".tipo_documento" do
    # Codigos Siesa
    it "N convierte a 31 (NIT)" do
      expect(described_class.tipo_documento("N")).to eq "31"
    end

    it "C convierte a 13 (CC)" do
      expect(described_class.tipo_documento("C")).to eq "13"
    end

    it "X convierte a 42 (extranjero)" do
      expect(described_class.tipo_documento("X")).to eq "42"
    end

    # Codigos del modelo Rails
    it "NIT     convierte a 31" do expect(described_class.tipo_documento("NIT")).to eq "31" end
    it "CC      convierte a 13" do expect(described_class.tipo_documento("CC")).to eq "13" end
    it "CE      convierte a 22" do expect(described_class.tipo_documento("CE")).to eq "22" end
    it "PA      convierte a 41" do expect(described_class.tipo_documento("PA")).to eq "41" end
    it "TE      convierte a 21" do expect(described_class.tipo_documento("TE")).to eq "21" end
    it "NIT_E   convierte a 50" do expect(described_class.tipo_documento("NIT_E")).to eq "50" end
    it "FID     convierte a 31" do expect(described_class.tipo_documento("FID")).to eq "31" end
    it "SIN_NIT convierte a 0"  do expect(described_class.tipo_documento("SIN_NIT")).to eq "0" end

    # Codigo numerico ya correcto
    it "pasa '31' sin modificar" do
      expect(described_class.tipo_documento("31")).to eq "31"
    end

    it "pasa '13' sin modificar" do
      expect(described_class.tipo_documento("13")).to eq "13"
    end

    # Casos edge
    it "devuelve nil si nil" do
      expect(described_class.tipo_documento(nil)).to be_nil
    end

    it "devuelve nil si codigo invalido" do
      expect(described_class.tipo_documento("ZZ")).to be_nil
    end

    it "es case-insensitive" do
      expect(described_class.tipo_documento("nit")).to eq "31"
    end
  end

  describe ".nombre" do
    it "convierte a mayusculas" do
      expect(described_class.nombre("juan")).to eq "JUAN"
    end

    it "elimina tilde a" do
      expect(described_class.nombre("María")).to eq "MARIA"
    end

    it "elimina tilde e" do
      expect(described_class.nombre("José")).to eq "JOSE"
    end

    it "elimina enne" do
      expect(described_class.nombre("Ñoño")).to eq "NONO"
    end

    it "elimina u umlaut" do
      expect(described_class.nombre("Müller")).to eq "MULLER"
    end

    it "conserva punto en SAS" do
      expect(described_class.nombre("Empresa S.A.S.")).to eq "EMPRESA S.A.S."
    end

    it "conserva guion" do
      expect(described_class.nombre("Garcia-Lopez")).to eq "GARCIA-LOPEZ"
    end

    it "colapsa espacios dobles" do
      expect(described_class.nombre("Juan  Carlos")).to eq "JUAN CARLOS"
    end

    it "hace strip" do
      expect(described_class.nombre("  Juan  ")).to eq "JUAN"
    end

    it "devuelve nil si nil" do
      expect(described_class.nombre(nil)).to be_nil
    end

    it "devuelve nil si vacio" do
      expect(described_class.nombre("")).to be_nil
    end

    it "maneja razon social con tilde de Compania" do
      expect(described_class.nombre("Compañía S.A.S")).to eq "COMPANIA S.A.S"
    end
  end

  describe ".direccion" do
    it "convierte a mayusculas" do
      expect(described_class.direccion("calle 49 # 2-68")).to eq "CALLE 49 # 2-68"
    end

    it "elimina tildes" do
      expect(described_class.direccion("Cárrera 5")).to eq "CARRERA 5"
    end

    it "hace strip" do
      expect(described_class.direccion("  Av. 1  ")).to eq "AV. 1"
    end

    it "devuelve nil si nil" do
      expect(described_class.direccion(nil)).to be_nil
    end

    it "devuelve nil si vacio" do
      expect(described_class.direccion("")).to be_nil
    end
  end

  describe ".valor" do
    it "redondea float hacia arriba" do
      expect(described_class.valor(1_500_000.75)).to eq 1_500_001
    end

    it "redondea float hacia abajo" do
      expect(described_class.valor(1_500_000.25)).to eq 1_500_000
    end

    it "pasa entero sin cambio" do
      expect(described_class.valor(500_000)).to eq 500_000
    end

    it "nil devuelve 0" do
      expect(described_class.valor(nil)).to eq 0
    end

    it "cero punto cero devuelve 0" do
      expect(described_class.valor(0.0)).to eq 0
    end

    it "valor negativo funciona" do
      expect(described_class.valor(-300_000.5)).to eq(-300_001)
    end

    it "string con puntos de miles" do
      expect(described_class.valor("1.500.000")).to eq 1_500_000
    end

    it "string con coma decimal" do
      expect(described_class.valor("1500000,75")).to eq 1_500_001
    end
  end

  describe ".codigo_departamento" do
    it "pad con cero si 1 digito" do
      expect(described_class.codigo_departamento("5")).to eq "05"
    end

    it "pasa 2 digitos sin cambio" do
      expect(described_class.codigo_departamento("11")).to eq "11"
    end

    it "convierte entero a string con pad" do
      expect(described_class.codigo_departamento(5)).to eq "05"
    end

    it "nil devuelve nil" do
      expect(described_class.codigo_departamento(nil)).to be_nil
    end

    it "texto no numerico devuelve nil" do
      expect(described_class.codigo_departamento("BL")).to be_nil
    end

    it "vacio devuelve nil" do
      expect(described_class.codigo_departamento("")).to be_nil
    end
  end

  describe ".codigo_municipio" do
    it "concatena depto y ciudad" do
      expect(described_class.codigo_municipio("11", "001")).to eq "11001"
    end

    it "pad depto a 2 digitos" do
      expect(described_class.codigo_municipio("5", "001")).to eq "05001"
    end

    it "pad ciudad a 3 digitos" do
      expect(described_class.codigo_municipio("11", "1")).to eq "11001"
    end

    it "nil depto devuelve nil" do
      expect(described_class.codigo_municipio(nil, "001")).to be_nil
    end

    it "nil ciudad devuelve nil" do
      expect(described_class.codigo_municipio("11", nil)).to be_nil
    end

    it "depto no numerico devuelve nil" do
      expect(described_class.codigo_municipio("BL", "BOL")).to be_nil
    end

    it "ciudad no numerica devuelve nil" do
      expect(described_class.codigo_municipio("11", "BOG")).to be_nil
    end

    it "Bogota codigo correcto" do
      expect(described_class.codigo_municipio("11", "001")).to eq "11001"
    end

    it "Medellin codigo correcto" do
      expect(described_class.codigo_municipio("05", "001")).to eq "05001"
    end
  end
end
