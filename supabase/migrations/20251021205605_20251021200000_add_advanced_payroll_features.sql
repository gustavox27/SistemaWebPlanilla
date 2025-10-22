/*
  # Módulos Avanzados de Planilla - S&M Contadores
  
  Extensión del sistema de planilla con funcionalidades avanzadas para cumplir
  con la normativa laboral peruana y gestión completa de recursos humanos.
  
  ## 1. Nuevas Tablas
  
  ### `pension_systems` - Sistemas de pensiones (AFP/ONP)
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `tipo_sistema` (text) - afp, onp
  - `afp_nombre` (text, nullable) - Nombre de la AFP (Prima, Integra, Profuturo, Habitat)
  - `cuspp` (text, nullable) - Código único AFP
  - `tipo_comision` (text, nullable) - flujo, mixta
  - `fecha_afiliacion` (date)
  - `is_active` (boolean)
  
  ### `payroll_concepts` - Conceptos de planilla (ingresos y descuentos)
  - `id` (uuid, clave primaria)
  - `company_id` (uuid, referencia a companies)
  - `codigo` (text) - Código del concepto
  - `nombre` (text) - Nombre del concepto
  - `tipo` (text) - ingreso, descuento
  - `categoria` (text) - remuneracion, bonificacion, descuento_ley, descuento_judicial, otros
  - `afecta_essalud` (boolean) - Si afecta base de EsSalud
  - `afecta_onp` (boolean) - Si afecta base de ONP
  - `afecta_renta_quinta` (boolean) - Si afecta impuesto a la renta
  - `is_active` (boolean)
  
  ### `payroll_details` - Detalles de planilla por trabajador y periodo
  - `id` (uuid, clave primaria)
  - `pay_period_id` (uuid, referencia a pay_periods)
  - `worker_id` (uuid, referencia a workers)
  - `dias_trabajados` (integer)
  - `dias_subsidio` (integer, default 0)
  - `dias_vacaciones` (integer, default 0)
  - `horas_extras_25` (decimal) - Horas extras al 25%
  - `horas_extras_35` (decimal) - Horas extras al 35%
  - `horas_extras_100` (decimal) - Horas extras al 100%
  - `total_ingresos` (decimal)
  - `total_descuentos` (decimal)
  - `neto_pagar` (decimal)
  - `aporte_essalud` (decimal) - 9% empleador
  - `aporte_afp_obligatorio` (decimal) - Aporte obligatorio AFP
  - `aporte_afp_comision` (decimal) - Comisión AFP
  - `aporte_afp_seguro` (decimal) - Seguro AFP
  - `aporte_onp` (decimal) - 13% ONP
  - `retencion_quinta` (decimal) - Retención 5ta categoría
  - `estado` (text) - borrador, aprobado, pagado
  - `fecha_pago` (date, nullable)
  
  ### `payroll_concept_details` - Detalle de conceptos aplicados
  - `id` (uuid, clave primaria)
  - `payroll_detail_id` (uuid, referencia a payroll_details)
  - `concept_id` (uuid, referencia a payroll_concepts)
  - `monto` (decimal)
  - `observaciones` (text, nullable)
  
  ### `worker_benefits` - Beneficios del trabajador
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `tiene_asignacion_familiar` (boolean, default false)
  - `num_hijos_menores` (integer, default 0)
  - `monto_asignacion_familiar` (decimal, default 0)
  
  ### `bonuses` - Bonificaciones y gratificaciones
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `tipo_bono` (text) - gratificacion_julio, gratificacion_diciembre, bono_extraordinario, otros
  - `periodo` (text) - YYYY-MM
  - `monto_base` (decimal)
  - `bonificacion_extraordinaria` (decimal) - 9% de la gratificación
  - `total` (decimal)
  - `estado` (text) - pendiente, pagado
  - `fecha_pago` (date, nullable)
  
  ### `cts_records` - Registros de CTS
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `periodo` (text) - Mayo o Noviembre
  - `anio` (integer)
  - `meses_computables` (integer)
  - `dias_computables` (integer)
  - `remuneracion_computable` (decimal)
  - `promedio_gratificaciones` (decimal)
  - `monto_cts` (decimal)
  - `deposito_realizado` (boolean, default false)
  - `fecha_deposito` (date, nullable)
  - `entidad_financiera` (text, nullable)
  - `numero_cuenta` (text, nullable)
  
  ### `vacations` - Gestión de vacaciones
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `anio_correspondiente` (integer) - Año al que corresponden las vacaciones
  - `dias_totales` (integer, default 30)
  - `dias_gozados` (integer, default 0)
  - `dias_pendientes` (integer, default 30)
  - `fecha_inicio` (date, nullable)
  - `fecha_fin` (date, nullable)
  - `estado` (text) - pendiente, aprobado, en_curso, completado, rechazado
  - `monto_pagado` (decimal, nullable)
  - `observaciones` (text, nullable)
  
  ### `vacation_requests` - Solicitudes de vacaciones
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `fecha_solicitud` (date)
  - `fecha_inicio_solicitada` (date)
  - `fecha_fin_solicitada` (date)
  - `dias_solicitados` (integer)
  - `motivo` (text, nullable)
  - `estado` (text) - pendiente, aprobado, rechazado
  - `aprobado_por` (uuid, nullable, referencia a users)
  - `fecha_aprobacion` (date, nullable)
  - `observaciones_aprobacion` (text, nullable)
  
  ### `leaves` - Licencias y permisos
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `tipo_licencia` (text) - medica, maternidad, paternidad, sin_goce, con_goce, fallecimiento, otros
  - `fecha_inicio` (date)
  - `fecha_fin` (date)
  - `dias_licencia` (integer)
  - `con_goce_haber` (boolean)
  - `documento_sustento` (text, nullable) - URL del documento
  - `estado` (text) - pendiente, aprobado, rechazado
  - `aprobado_por` (uuid, nullable, referencia a users)
  - `fecha_aprobacion` (date, nullable)
  - `observaciones` (text, nullable)
  
  ### `loans` - Préstamos y adelantos
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `tipo_prestamo` (text) - adelanto, prestamo
  - `monto_total` (decimal)
  - `num_cuotas` (integer)
  - `monto_cuota` (decimal)
  - `cuotas_pagadas` (integer, default 0)
  - `saldo_pendiente` (decimal)
  - `fecha_otorgamiento` (date)
  - `estado` (text) - activo, pagado, cancelado
  - `observaciones` (text, nullable)
  
  ### `loan_payments` - Pagos de préstamos
  - `id` (uuid, clave primaria)
  - `loan_id` (uuid, referencia a loans)
  - `payroll_detail_id` (uuid, referencia a payroll_details)
  - `numero_cuota` (integer)
  - `monto_pagado` (decimal)
  - `fecha_pago` (date)
  
  ### `tax_projections` - Proyecciones de renta de 5ta categoría
  - `id` (uuid, clave primaria)
  - `worker_id` (uuid, referencia a workers)
  - `anio` (integer)
  - `mes` (integer)
  - `remuneracion_bruta_anual_proyectada` (decimal)
  - `deducciones_uit` (decimal) - 7 UIT
  - `base_imponible` (decimal)
  - `impuesto_calculado` (decimal)
  - `retencion_mensual` (decimal)
  
  ### `plame_exports` - Exportaciones PLAME
  - `id` (uuid, clave primaria)
  - `company_id` (uuid, referencia a companies)
  - `pay_period_id` (uuid, referencia a pay_periods)
  - `periodo` (text) - YYYY-MM
  - `archivo_generado` (text) - URL del archivo
  - `fecha_generacion` (timestamptz)
  - `generado_por` (uuid, referencia a users)
  
  ### `payroll_reports` - Reportes de planilla
  - `id` (uuid, clave primaria)
  - `company_id` (uuid, referencia a companies)
  - `tipo_reporte` (text) - planilla_mensual, boletas, resumen_anual, afp_net, plame
  - `periodo_inicio` (text)
  - `periodo_fin` (text)
  - `parametros` (jsonb) - Parámetros adicionales del reporte
  - `archivo_generado` (text, nullable) - URL del archivo generado
  - `fecha_generacion` (timestamptz)
  - `generado_por` (uuid, referencia a users)
  
  ## 2. Seguridad
  
  - Habilitar RLS en todas las nuevas tablas
  - Los administradores pueden acceder a todos los datos de la empresa
  - RRHH puede gestionar datos de trabajadores de su empresa
  - Los trabajadores solo pueden ver sus propios datos
  
  ## 3. Notas Importantes
  
  - Tasas AFP vigentes en Perú (2024):
    * Aporte obligatorio: 10%
    * Comisión: varía según AFP (1.47% - 1.60%)
    * Seguro: 1.36%
  - Tasa ONP: 13%
  - Aporte EsSalud empleador: 9%
  - Asignación familiar: 10% de la RMV (S/ 102.50 en 2024)
  - Gratificaciones: Julio y Diciembre + 9% bonificación extraordinaria
  - CTS: Se deposita en Mayo y Noviembre
  - Vacaciones: 30 días por año trabajado
*/

-- Tabla de sistemas de pensiones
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
  updated_at timestamptz DEFAULT now(),
  UNIQUE(worker_id, is_active)
);

-- Tabla de conceptos de planilla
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

-- Tabla de beneficios del trabajador
CREATE TABLE IF NOT EXISTS worker_benefits (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL UNIQUE REFERENCES workers(id) ON DELETE CASCADE,
  tiene_asignacion_familiar boolean DEFAULT false,
  num_hijos_menores integer DEFAULT 0,
  monto_asignacion_familiar decimal(10,2) DEFAULT 0,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Tabla de detalles de planilla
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

-- Tabla de detalle de conceptos aplicados
CREATE TABLE IF NOT EXISTS payroll_concept_details (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  payroll_detail_id uuid NOT NULL REFERENCES payroll_details(id) ON DELETE CASCADE,
  concept_id uuid NOT NULL REFERENCES payroll_concepts(id) ON DELETE CASCADE,
  monto decimal(10,2) NOT NULL,
  observaciones text,
  created_at timestamptz DEFAULT now()
);

-- Tabla de bonificaciones y gratificaciones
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

-- Tabla de CTS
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

-- Tabla de vacaciones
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

-- Tabla de solicitudes de vacaciones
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

-- Tabla de licencias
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

-- Tabla de préstamos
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

-- Tabla de pagos de préstamos
CREATE TABLE IF NOT EXISTS loan_payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  loan_id uuid NOT NULL REFERENCES loans(id) ON DELETE CASCADE,
  payroll_detail_id uuid NOT NULL REFERENCES payroll_details(id) ON DELETE CASCADE,
  numero_cuota integer NOT NULL,
  monto_pagado decimal(10,2) NOT NULL,
  fecha_pago date NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Tabla de proyecciones de impuesto a la renta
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

-- Tabla de exportaciones PLAME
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

-- Tabla de reportes de planilla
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

-- Habilitar Row Level Security en todas las nuevas tablas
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

-- Políticas RLS para pension_systems
CREATE POLICY "Trabajadores pueden ver su propio sistema de pensiones"
  ON pension_systems FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden ver sistemas de pensiones de su empresa"
  ON pension_systems FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar sistemas de pensiones"
  ON pension_systems FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para payroll_concepts
CREATE POLICY "Usuarios pueden ver conceptos de su empresa"
  ON payroll_concepts FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users WHERE users.id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar conceptos"
  ON payroll_concepts FOR ALL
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

-- Políticas RLS para worker_benefits
CREATE POLICY "Trabajadores pueden ver sus propios beneficios"
  ON worker_benefits FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar beneficios"
  ON worker_benefits FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para payroll_details
CREATE POLICY "Trabajadores pueden ver sus propios detalles de planilla"
  ON payroll_details FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar planilla"
  ON payroll_details FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para payroll_concept_details
CREATE POLICY "Trabajadores pueden ver detalles de conceptos de su planilla"
  ON payroll_concept_details FOR SELECT
  TO authenticated
  USING (
    payroll_detail_id IN (
      SELECT pd.id FROM payroll_details pd
      INNER JOIN workers w ON w.id = pd.worker_id
      WHERE w.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar detalles de conceptos"
  ON payroll_concept_details FOR ALL
  TO authenticated
  USING (
    payroll_detail_id IN (
      SELECT pd.id FROM payroll_details pd
      INNER JOIN workers w ON w.id = pd.worker_id
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    payroll_detail_id IN (
      SELECT pd.id FROM payroll_details pd
      INNER JOIN workers w ON w.id = pd.worker_id
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para bonuses
CREATE POLICY "Trabajadores pueden ver sus propios bonos"
  ON bonuses FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar bonos"
  ON bonuses FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para cts_records
CREATE POLICY "Trabajadores pueden ver sus propios registros de CTS"
  ON cts_records FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar CTS"
  ON cts_records FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para vacations
CREATE POLICY "Trabajadores pueden ver sus propias vacaciones"
  ON vacations FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar vacaciones"
  ON vacations FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para vacation_requests
CREATE POLICY "Trabajadores pueden ver sus propias solicitudes"
  ON vacation_requests FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Trabajadores pueden crear solicitudes de vacaciones"
  ON vacation_requests FOR INSERT
  TO authenticated
  WITH CHECK (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar solicitudes de vacaciones"
  ON vacation_requests FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para leaves
CREATE POLICY "Trabajadores pueden ver sus propias licencias"
  ON leaves FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Trabajadores pueden crear solicitudes de licencia"
  ON leaves FOR INSERT
  TO authenticated
  WITH CHECK (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar licencias"
  ON leaves FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para loans
CREATE POLICY "Trabajadores pueden ver sus propios préstamos"
  ON loans FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar préstamos"
  ON loans FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para loan_payments
CREATE POLICY "Trabajadores pueden ver pagos de sus préstamos"
  ON loan_payments FOR SELECT
  TO authenticated
  USING (
    loan_id IN (
      SELECT l.id FROM loans l
      INNER JOIN workers w ON w.id = l.worker_id
      WHERE w.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar pagos de préstamos"
  ON loan_payments FOR ALL
  TO authenticated
  USING (
    loan_id IN (
      SELECT l.id FROM loans l
      INNER JOIN workers w ON w.id = l.worker_id
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    loan_id IN (
      SELECT l.id FROM loans l
      INNER JOIN workers w ON w.id = l.worker_id
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para tax_projections
CREATE POLICY "Trabajadores pueden ver sus propias proyecciones"
  ON tax_projections FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden gestionar proyecciones"
  ON tax_projections FOR ALL
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  )
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para plame_exports
CREATE POLICY "Usuarios pueden ver exportaciones PLAME de su empresa"
  ON plame_exports FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users WHERE users.id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden crear exportaciones PLAME"
  ON plame_exports FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

-- Políticas RLS para payroll_reports
CREATE POLICY "Usuarios pueden ver reportes de su empresa"
  ON payroll_reports FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users WHERE users.id = auth.uid()
    )
  );

CREATE POLICY "Admins y RRHH pueden crear reportes"
  ON payroll_reports FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

-- Crear índices para optimizar el rendimiento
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