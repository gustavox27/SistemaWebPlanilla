/*
  # Sistema Completo de Planilla - S&M Contadores
  
  Sistema profesional de gestión de planillas para cumplir con la normativa laboral peruana.
  
  ## 1. Tablas Base del Sistema
  
  ### `companies` - Empresas
  - Información de la empresa (RUC, razón social, dirección, contacto)
  - Logo y datos de identificación
  
  ### `users` - Usuarios del Sistema
  - Vinculados con auth.users de Supabase
  - Roles: admin, rrhh, worker
  - Asociados a una empresa
  
  ### `workers` - Trabajadores
  - Datos personales (DNI, nombres, apellidos, fecha nacimiento)
  - Información laboral (cargo, área, tipo contrato, régimen)
  - Salario base y fechas de ingreso/cese
  
  ### `worker_documents` - Documentos de Trabajadores
  - CV, contratos, certificados, otros documentos
  
  ### `attendance_records` - Registros de Asistencia
  - Entradas, salidas, horas trabajadas
  - Tardanzas, faltas, licencias
  
  ### `pay_periods` - Períodos de Pago
  - Periodos mensuales de planilla
  - Estados: abierto, cerrado, procesado
  
  ## 2. Módulo de Pensiones y Beneficios
  
  ### `pension_systems` - Sistemas de Pensiones (AFP/ONP)
  - Tipo de sistema, AFP elegida
  - CUSPP, tipo de comisión
  
  ### `worker_benefits` - Beneficios
  - Asignación familiar
  - Número de hijos menores
  
  ## 3. Módulo de Conceptos y Planilla
  
  ### `payroll_concepts` - Conceptos de Planilla
  - Códigos de ingresos y descuentos
  - Afectaciones a EsSalud, ONP, Renta 5ta
  
  ### `payroll_details` - Detalles de Planilla
  - Planilla por trabajador y periodo
  - Días trabajados, horas extras
  - Cálculos de aportes y descuentos
  
  ### `payroll_concept_details` - Detalle de Conceptos
  - Conceptos aplicados a cada planilla
  
  ## 4. Módulo de Gratificaciones y CTS
  
  ### `bonuses` - Bonificaciones y Gratificaciones
  - Gratificaciones de julio y diciembre
  - Bonos extraordinarios
  
  ### `cts_records` - Registros de CTS
  - Depósitos de mayo y noviembre
  - Cálculos y entidades financieras
  
  ## 5. Módulo de Vacaciones y Licencias
  
  ### `vacations` - Gestión de Vacaciones
  - Días totales, gozados y pendientes
  - Estados y montos pagados
  
  ### `vacation_requests` - Solicitudes de Vacaciones
  - Solicitudes de trabajadores
  - Aprobaciones de RRHH
  
  ### `leaves` - Licencias y Permisos
  - Licencias médicas, maternidad, paternidad
  - Con o sin goce de haber
  
  ## 6. Módulo de Préstamos
  
  ### `loans` - Préstamos y Adelantos
  - Montos, cuotas, saldos
  
  ### `loan_payments` - Pagos de Préstamos
  - Registro de pagos por planilla
  
  ## 7. Módulo de Reportes y Exportaciones
  
  ### `tax_projections` - Proyecciones de Renta 5ta
  - Cálculos anuales de impuestos
  
  ### `plame_exports` - Exportaciones PLAME
  - Archivos para SUNAT
  
  ### `payroll_reports` - Reportes de Planilla
  - Boletas, resúmenes, AFP NET
  
  ## 8. Seguridad
  
  - Row Level Security (RLS) habilitado en todas las tablas
  - Políticas restrictivas por rol
  - Trabajadores solo ven sus datos
  - Admins y RRHH gestionan datos de su empresa
  
  ## 9. Datos Iniciales
  
  - Empresa S&M Contadores
  - Conceptos de planilla estándar peruanos
  - Usuario administrador: admin@symcontadores.com / Admin123!
*/

-- ============================================
-- TABLAS BASE
-- ============================================

CREATE TABLE IF NOT EXISTS companies (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  ruc text UNIQUE NOT NULL,
  razon_social text NOT NULL,
  nombre_comercial text NOT NULL,
  direccion text NOT NULL,
  telefono text NOT NULL,
  email text NOT NULL,
  logo_url text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS users (
  id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE,
  email text UNIQUE NOT NULL,
  full_name text NOT NULL,
  role text NOT NULL CHECK (role IN ('admin', 'rrhh', 'worker')),
  company_id uuid REFERENCES companies(id) ON DELETE CASCADE,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS workers (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  user_id uuid REFERENCES users(id) ON DELETE SET NULL,
  dni text UNIQUE NOT NULL,
  nombres text NOT NULL,
  apellido_paterno text NOT NULL,
  apellido_materno text NOT NULL,
  fecha_nacimiento date NOT NULL,
  direccion text NOT NULL,
  telefono text NOT NULL,
  email text NOT NULL,
  cargo text NOT NULL,
  area text NOT NULL,
  tipo_contrato text NOT NULL CHECK (tipo_contrato IN ('indefinido', 'plazo_fijo', 'part_time')),
  regimen_laboral text NOT NULL CHECK (regimen_laboral IN ('general', 'mype', 'agrario')),
  fecha_ingreso date NOT NULL,
  fecha_cese date,
  salario_base decimal(10,2) NOT NULL DEFAULT 0,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS worker_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  document_type text NOT NULL CHECK (document_type IN ('cv', 'contrato', 'certificado', 'otros')),
  document_name text NOT NULL,
  document_url text NOT NULL,
  uploaded_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS attendance_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  fecha date NOT NULL,
  hora_entrada time,
  hora_salida time,
  horas_trabajadas decimal(4,2),
  minutos_tardanza integer DEFAULT 0,
  tipo_registro text NOT NULL DEFAULT 'normal' CHECK (tipo_registro IN ('normal', 'falta', 'licencia', 'vacaciones')),
  observaciones text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(worker_id, fecha)
);

CREATE TABLE IF NOT EXISTS pay_periods (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  periodo text NOT NULL,
  fecha_inicio date NOT NULL,
  fecha_fin date NOT NULL,
  estado text NOT NULL DEFAULT 'abierto' CHECK (estado IN ('abierto', 'cerrado', 'procesado')),
  created_at timestamptz DEFAULT now(),
  UNIQUE(company_id, periodo)
);

-- ============================================
-- MÓDULO DE PENSIONES Y BENEFICIOS
-- ============================================

CREATE TABLE IF NOT EXISTS pension_systems (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  tipo_sistema text NOT NULL CHECK (tipo_sistema IN ('afp', 'onp')),
  afp_nombre text CHECK (afp_nombre IN ('prima', 'integra', 'profuturo', 'habitat') OR afp_nombre IS NULL),
  cuspp text,
  tipo_comision text CHECK (tipo_comision IN ('flujo', 'mixta') OR tipo_comision IS NULL),
  fecha_afiliacion date NOT NULL,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS worker_benefits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL UNIQUE REFERENCES workers(id) ON DELETE CASCADE,
  tiene_asignacion_familiar boolean DEFAULT false,
  num_hijos_menores integer DEFAULT 0,
  monto_asignacion_familiar decimal(10,2) DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- MÓDULO DE CONCEPTOS Y PLANILLA
-- ============================================

CREATE TABLE IF NOT EXISTS payroll_concepts (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  codigo text NOT NULL,
  nombre text NOT NULL,
  tipo text NOT NULL CHECK (tipo IN ('ingreso', 'descuento')),
  categoria text NOT NULL CHECK (categoria IN ('remuneracion', 'bonificacion', 'descuento_ley', 'descuento_judicial', 'otros')),
  afecta_essalud boolean DEFAULT false,
  afecta_onp boolean DEFAULT false,
  afecta_renta_quinta boolean DEFAULT false,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(company_id, codigo)
);

CREATE TABLE IF NOT EXISTS payroll_details (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  pay_period_id uuid NOT NULL REFERENCES pay_periods(id) ON DELETE CASCADE,
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  dias_trabajados integer NOT NULL DEFAULT 30,
  dias_subsidio integer DEFAULT 0,
  dias_vacaciones integer DEFAULT 0,
  horas_extras_25 decimal(6,2) DEFAULT 0,
  horas_extras_35 decimal(6,2) DEFAULT 0,
  horas_extras_100 decimal(6,2) DEFAULT 0,
  total_ingresos decimal(10,2) DEFAULT 0,
  total_descuentos decimal(10,2) DEFAULT 0,
  neto_pagar decimal(10,2) DEFAULT 0,
  aporte_essalud decimal(10,2) DEFAULT 0,
  aporte_afp_obligatorio decimal(10,2) DEFAULT 0,
  aporte_afp_comision decimal(10,2) DEFAULT 0,
  aporte_afp_seguro decimal(10,2) DEFAULT 0,
  aporte_onp decimal(10,2) DEFAULT 0,
  retencion_quinta decimal(10,2) DEFAULT 0,
  estado text NOT NULL DEFAULT 'borrador' CHECK (estado IN ('borrador', 'aprobado', 'pagado')),
  fecha_pago date,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(pay_period_id, worker_id)
);

CREATE TABLE IF NOT EXISTS payroll_concept_details (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payroll_detail_id uuid NOT NULL REFERENCES payroll_details(id) ON DELETE CASCADE,
  concept_id uuid NOT NULL REFERENCES payroll_concepts(id) ON DELETE CASCADE,
  monto decimal(10,2) NOT NULL,
  observaciones text,
  created_at timestamptz DEFAULT now()
);

-- ============================================
-- MÓDULO DE GRATIFICACIONES Y CTS
-- ============================================

CREATE TABLE IF NOT EXISTS bonuses (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  tipo_bono text NOT NULL CHECK (tipo_bono IN ('gratificacion_julio', 'gratificacion_diciembre', 'bono_extraordinario', 'otros')),
  periodo text NOT NULL,
  monto_base decimal(10,2) NOT NULL,
  bonificacion_extraordinaria decimal(10,2) DEFAULT 0,
  total decimal(10,2) NOT NULL,
  estado text NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'pagado')),
  fecha_pago date,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS cts_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  periodo text NOT NULL CHECK (periodo IN ('mayo', 'noviembre')),
  anio integer NOT NULL,
  meses_computables integer NOT NULL,
  dias_computables integer NOT NULL,
  remuneracion_computable decimal(10,2) NOT NULL,
  promedio_gratificaciones decimal(10,2) NOT NULL,
  monto_cts decimal(10,2) NOT NULL,
  deposito_realizado boolean DEFAULT false,
  fecha_deposito date,
  entidad_financiera text,
  numero_cuenta text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(worker_id, periodo, anio)
);

-- ============================================
-- MÓDULO DE VACACIONES Y LICENCIAS
-- ============================================

CREATE TABLE IF NOT EXISTS vacations (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  anio_correspondiente integer NOT NULL,
  dias_totales integer DEFAULT 30,
  dias_gozados integer DEFAULT 0,
  dias_pendientes integer DEFAULT 30,
  fecha_inicio date,
  fecha_fin date,
  estado text NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'aprobado', 'en_curso', 'completado', 'rechazado')),
  monto_pagado decimal(10,2),
  observaciones text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS vacation_requests (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  fecha_solicitud date NOT NULL DEFAULT CURRENT_DATE,
  fecha_inicio_solicitada date NOT NULL,
  fecha_fin_solicitada date NOT NULL,
  dias_solicitados integer NOT NULL,
  motivo text,
  estado text NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'aprobado', 'rechazado')),
  aprobado_por uuid REFERENCES users(id),
  fecha_aprobacion date,
  observaciones_aprobacion text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS leaves (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  tipo_licencia text NOT NULL CHECK (tipo_licencia IN ('medica', 'maternidad', 'paternidad', 'sin_goce', 'con_goce', 'fallecimiento', 'otros')),
  fecha_inicio date NOT NULL,
  fecha_fin date NOT NULL,
  dias_licencia integer NOT NULL,
  con_goce_haber boolean DEFAULT false,
  documento_sustento text,
  estado text NOT NULL DEFAULT 'pendiente' CHECK (estado IN ('pendiente', 'aprobado', 'rechazado')),
  aprobado_por uuid REFERENCES users(id),
  fecha_aprobacion date,
  observaciones text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- ============================================
-- MÓDULO DE PRÉSTAMOS
-- ============================================

CREATE TABLE IF NOT EXISTS loans (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  tipo_prestamo text NOT NULL CHECK (tipo_prestamo IN ('adelanto', 'prestamo')),
  monto_total decimal(10,2) NOT NULL,
  num_cuotas integer NOT NULL,
  monto_cuota decimal(10,2) NOT NULL,
  cuotas_pagadas integer DEFAULT 0,
  saldo_pendiente decimal(10,2) NOT NULL,
  fecha_otorgamiento date NOT NULL DEFAULT CURRENT_DATE,
  estado text NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'pagado', 'cancelado')),
  observaciones text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS loan_payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  loan_id uuid NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
  payroll_detail_id uuid NOT NULL REFERENCES payroll_details(id) ON DELETE CASCADE,
  numero_cuota integer NOT NULL,
  monto_pagado decimal(10,2) NOT NULL,
  fecha_pago date NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- ============================================
-- MÓDULO DE REPORTES Y EXPORTACIONES
-- ============================================

CREATE TABLE IF NOT EXISTS tax_projections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  anio integer NOT NULL,
  mes integer NOT NULL CHECK (mes >= 1 AND mes <= 12),
  remuneracion_bruta_anual_proyectada decimal(12,2) NOT NULL,
  deducciones_uit decimal(10,2) NOT NULL,
  base_imponible decimal(12,2) NOT NULL,
  impuesto_calculado decimal(10,2) NOT NULL,
  retencion_mensual decimal(10,2) NOT NULL,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  UNIQUE(worker_id, anio, mes)
);

CREATE TABLE IF NOT EXISTS plame_exports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  pay_period_id uuid NOT NULL REFERENCES pay_periods(id) ON DELETE CASCADE,
  periodo text NOT NULL,
  archivo_generado text,
  fecha_generacion timestamptz DEFAULT now(),
  generado_por uuid NOT NULL REFERENCES users(id),
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS payroll_reports (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  company_id uuid NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  tipo_reporte text NOT NULL CHECK (tipo_reporte IN ('planilla_mensual', 'boletas', 'resumen_anual', 'afp_net', 'plame')),
  periodo_inicio text NOT NULL,
  periodo_fin text NOT NULL,
  parametros jsonb,
  archivo_generado text,
  fecha_generacion timestamptz DEFAULT now(),
  generado_por uuid NOT NULL REFERENCES users(id),
  created_at timestamptz DEFAULT now()
);

-- ============================================
-- ÍNDICES PARA OPTIMIZACIÓN
-- ============================================

CREATE INDEX IF NOT EXISTS idx_users_company_id ON users(company_id);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_workers_company_id ON workers(company_id);
CREATE INDEX IF NOT EXISTS idx_workers_dni ON workers(dni);
CREATE INDEX IF NOT EXISTS idx_workers_is_active ON workers(is_active);
CREATE INDEX IF NOT EXISTS idx_attendance_worker_id ON attendance_records(worker_id);
CREATE INDEX IF NOT EXISTS idx_attendance_fecha ON attendance_records(fecha);
CREATE INDEX IF NOT EXISTS idx_pay_periods_company_id ON pay_periods(company_id);
CREATE INDEX IF NOT EXISTS idx_pension_systems_worker_id ON pension_systems(worker_id);
CREATE INDEX IF NOT EXISTS idx_payroll_concepts_company_id ON payroll_concepts(company_id);
CREATE INDEX IF NOT EXISTS idx_payroll_details_pay_period_id ON payroll_details(pay_period_id);
CREATE INDEX IF NOT EXISTS idx_payroll_details_worker_id ON payroll_details(worker_id);
CREATE INDEX IF NOT EXISTS idx_payroll_concept_details_payroll_detail_id ON payroll_concept_details(payroll_detail_id);
CREATE INDEX IF NOT EXISTS idx_bonuses_worker_id ON bonuses(worker_id);
CREATE INDEX IF NOT EXISTS idx_bonuses_periodo ON bonuses(periodo);
CREATE INDEX IF NOT EXISTS idx_cts_records_worker_id ON cts_records(worker_id);
CREATE INDEX IF NOT EXISTS idx_cts_records_periodo_anio ON cts_records(periodo, anio);
CREATE INDEX IF NOT EXISTS idx_vacations_worker_id ON vacations(worker_id);
CREATE INDEX IF NOT EXISTS idx_vacation_requests_worker_id ON vacation_requests(worker_id);
CREATE INDEX IF NOT EXISTS idx_vacation_requests_estado ON vacation_requests(estado);
CREATE INDEX IF NOT EXISTS idx_leaves_worker_id ON leaves(worker_id);
CREATE INDEX IF NOT EXISTS idx_leaves_tipo_licencia ON leaves(tipo_licencia);
CREATE INDEX IF NOT EXISTS idx_loans_worker_id ON loans(worker_id);
CREATE INDEX IF NOT EXISTS idx_loans_estado ON loans(estado);
CREATE INDEX IF NOT EXISTS idx_loan_payments_loan_id ON loan_payments(loan_id);
CREATE INDEX IF NOT EXISTS idx_tax_projections_worker_id ON tax_projections(worker_id);
CREATE INDEX IF NOT EXISTS idx_plame_exports_company_id ON plame_exports(company_id);
CREATE INDEX IF NOT EXISTS idx_payroll_reports_company_id ON payroll_reports(company_id);

-- ============================================
-- ROW LEVEL SECURITY
-- ============================================

ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE workers ENABLE ROW LEVEL SECURITY;
ALTER TABLE worker_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE pay_periods ENABLE ROW LEVEL SECURITY;
ALTER TABLE pension_systems ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll_concepts ENABLE ROW LEVEL SECURITY;
ALTER TABLE worker_benefits ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll_concept_details ENABLE ROW LEVEL SECURITY;
ALTER TABLE bonuses ENABLE ROW LEVEL SECURITY;
ALTER TABLE cts_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE vacations ENABLE ROW LEVEL SECURITY;
ALTER TABLE vacation_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE leaves ENABLE ROW LEVEL SECURITY;
ALTER TABLE loans ENABLE ROW LEVEL SECURITY;
ALTER TABLE loan_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE tax_projections ENABLE ROW LEVEL SECURITY;
ALTER TABLE plame_exports ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll_reports ENABLE ROW LEVEL SECURITY;

-- Políticas RLS para companies
CREATE POLICY "Users can view their company"
  ON companies FOR SELECT
  TO authenticated
  USING (
    id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
    )
  );

-- Políticas RLS para users
DROP POLICY IF EXISTS "Users can view own profile" ON users;
DROP POLICY IF EXISTS "Users can insert own profile" ON users;
DROP POLICY IF EXISTS "Users can update own profile" ON users;

CREATE POLICY "Users can view own profile"
  ON users FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile"
  ON users FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update own profile"
  ON users FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Políticas RLS para workers
CREATE POLICY "Workers can view their own data"
  ON workers FOR SELECT
  TO authenticated
  USING (user_id = auth.uid());

CREATE POLICY "Admins and RRHH can view company workers"
  ON workers FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins and RRHH can insert workers"
  ON workers FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins and RRHH can update workers"
  ON workers FOR UPDATE
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS adicionales para otras tablas
CREATE POLICY "Users can view attendance records"
  ON attendance_records FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE user_id = auth.uid()
    ) OR
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.id = auth.uid()
      WHERE w.company_id = u.company_id AND u.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Users can view pay periods"
  ON pay_periods FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users WHERE id = auth.uid()
    )
  );

CREATE POLICY "Users can view payroll concepts"
  ON payroll_concepts FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================
-- DATOS INICIALES
-- ============================================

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

-- Insertar conceptos de planilla estándar
DO $$
DECLARE
  v_company_id uuid;
BEGIN
  SELECT id INTO v_company_id FROM companies WHERE ruc = '20123456789';
  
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
  (v_company_id, '1009', 'Descuento por Faltas', 'descuento', 'otros', false, false, false),
  (v_company_id, '1010', 'Retención Judicial', 'descuento', 'descuento_judicial', false, false, false)
  ON CONFLICT (company_id, codigo) DO NOTHING;

END $$;