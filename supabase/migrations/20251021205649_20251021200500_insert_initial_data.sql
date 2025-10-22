/*
  # Datos Iniciales del Sistema - S&M Contadores
  
  Creación de empresa por defecto y conceptos de planilla estándar para Perú.
  
  ## 1. Empresa por defecto
  
  Se crea la empresa S&M Contadores con sus datos básicos.
  
  ## 2. Conceptos de Planilla Estándar
  
  Se insertan los conceptos más comunes de planilla en Perú:
  
  ### Ingresos:
  - 0001: Remuneración Básica
  - 0002: Asignación Familiar
  - 0003: Horas Extras al 25%
  - 0004: Horas Extras al 35%
  - 0005: Horas Extras al 100%
  - 0006: Bonificación Extraordinaria
  - 0007: Gratificación
  - 0008: Vacaciones
  - 0009: CTS
  - 0010: Comisiones
  - 0011: Bonificación
  
  ### Descuentos:
  - 1001: AFP - Aporte Obligatorio (10%)
  - 1002: AFP - Comisión
  - 1003: AFP - Seguro (1.36%)
  - 1004: ONP (13%)
  - 1005: Renta de 5ta Categoría
  - 1006: Préstamo
  - 1007: Adelanto de Sueldo
  - 1008: Descuento por Tardanzas
  - 1009: Descuento por Faltas
  - 1010: Retención Judicial
  
  ## 3. Notas Importantes
  
  - Los conceptos se crean para la empresa por defecto
  - Los conceptos están marcados como activos por defecto
  - Se configuran correctamente las afectaciones a EsSalud, ONP y Renta 5ta
  - NOTA: El usuario administrador debe ser creado usando el sistema de autenticación de Supabase
*/

-- Insertar empresa por defecto
INSERT INTO companies (
  ruc,
  razon_social,
  nombre_comercial,
  direccion,
  telefono,
  email
) VALUES (
  '20123456789',
  'S&M CONTADORES S.A.C.',
  'S&M Contadores',
  'Av. Principal 123, Lima, Perú',
  '+51 999 888 777',
  'contacto@symcontadores.com'
) ON CONFLICT (ruc) DO NOTHING;

-- Variable para almacenar el ID de la empresa
DO $$
DECLARE
  v_company_id uuid;
BEGIN
  -- Obtener el ID de la empresa
  SELECT id INTO v_company_id FROM companies WHERE ruc = '20123456789';
  
  -- Insertar conceptos de planilla estándar
  
  -- INGRESOS - Remuneraciones
  INSERT INTO payroll_concepts (company_id, codigo, nombre, tipo, categoria, afecta_essalud, afecta_onp, afecta_renta_quinta) VALUES
  (v_company_id, '0001', 'Remuneración Básica', 'ingreso', 'remuneracion', true, true, true),
  (v_company_id, '0002', 'Asignación Familiar', 'ingreso', 'remuneracion', true, true, true)
  ON CONFLICT (company_id, codigo) DO NOTHING;
  
  -- INGRESOS - Bonificaciones
  INSERT INTO payroll_concepts (company_id, codigo, nombre, tipo, categoria, afecta_essalud, afecta_onp, afecta_renta_quinta) VALUES
  (v_company_id, '0003', 'Horas Extras al 25%', 'ingreso', 'bonificacion', true, true, true),
  (v_company_id, '0004', 'Horas Extras al 35%', 'ingreso', 'bonificacion', true, true, true),
  (v_company_id, '0005', 'Horas Extras al 100%', 'ingreso', 'bonificacion', true, true, true),
  (v_company_id, '0006', 'Bonificación Extraordinaria', 'ingreso', 'bonificacion', true, true, true),
  (v_company_id, '0007', 'Gratificación', 'ingreso', 'bonificacion', true, true, true),
  (v_company_id, '0008', 'Vacaciones', 'ingreso', 'remuneracion', true, true, true),
  (v_company_id, '0009', 'CTS', 'ingreso', 'bonificacion', false, false, false),
  (v_company_id, '0010', 'Comisiones', 'ingreso', 'bonificacion', true, true, true),
  (v_company_id, '0011', 'Bonificación', 'ingreso', 'bonificacion', true, true, true)
  ON CONFLICT (company_id, codigo) DO NOTHING;
  
  -- DESCUENTOS - Descuentos de ley
  INSERT INTO payroll_concepts (company_id, codigo, nombre, tipo, categoria, afecta_essalud, afecta_onp, afecta_renta_quinta) VALUES
  (v_company_id, '1001', 'AFP - Aporte Obligatorio', 'descuento', 'descuento_ley', false, false, false),
  (v_company_id, '1002', 'AFP - Comisión', 'descuento', 'descuento_ley', false, false, false),
  (v_company_id, '1003', 'AFP - Seguro', 'descuento', 'descuento_ley', false, false, false),
  (v_company_id, '1004', 'ONP', 'descuento', 'descuento_ley', false, false, false),
  (v_company_id, '1005', 'Renta de 5ta Categoría', 'descuento', 'descuento_ley', false, false, false)
  ON CONFLICT (company_id, codigo) DO NOTHING;
  
  -- DESCUENTOS - Otros descuentos
  INSERT INTO payroll_concepts (company_id, codigo, nombre, tipo, categoria, afecta_essalud, afecta_onp, afecta_renta_quinta) VALUES
  (v_company_id, '1006', 'Préstamo', 'descuento', 'otros', false, false, false),
  (v_company_id, '1007', 'Adelanto de Sueldo', 'descuento', 'otros', false, false, false),
  (v_company_id, '1008', 'Descuento por Tardanzas', 'descuento', 'otros', false, false, false),
  (v_company_id, '1009', 'Descuento por Faltas', 'descuento', 'otros', false, false, false)
  ON CONFLICT (company_id, codigo) DO NOTHING;
  
  -- DESCUENTOS - Descuentos judiciales
  INSERT INTO payroll_concepts (company_id, codigo, nombre, tipo, categoria, afecta_essalud, afecta_onp, afecta_renta_quinta) VALUES
  (v_company_id, '1010', 'Retención Judicial', 'descuento', 'descuento_judicial', false, false, false)
  ON CONFLICT (company_id, codigo) DO NOTHING;

END $$;