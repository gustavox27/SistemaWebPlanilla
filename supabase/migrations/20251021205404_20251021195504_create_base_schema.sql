/*
  # Sistema de Planilla - S&M Contadores
  
  Base schema for payroll management system compliant with Peruvian labor regulations.
  
  ## 1. New Tables
  
  ### `companies`
  - `id` (uuid, primary key)
  - `ruc` (text, unique, 11 digits) - Peruvian tax ID
  - `razon_social` (text) - Legal company name
  - `nombre_comercial` (text) - Commercial name
  - `direccion` (text) - Address
  - `telefono` (text) - Phone
  - `email` (text) - Email
  - `logo_url` (text, nullable) - Company logo
  - `created_at` (timestamptz)
  - `updated_at` (timestamptz)
  
  ### `users`
  - `id` (uuid, primary key, references auth.users)
  - `email` (text, unique)
  - `full_name` (text)
  - `role` (text) - admin, rrhh, worker
  - `company_id` (uuid, references companies)
  - `is_active` (boolean)
  - `created_at` (timestamptz)
  - `updated_at` (timestamptz)
  
  ### `workers`
  - `id` (uuid, primary key)
  - `company_id` (uuid, references companies)
  - `user_id` (uuid, nullable, references users)
  - `dni` (text, unique, 8 digits)
  - `nombres` (text)
  - `apellido_paterno` (text)
  - `apellido_materno` (text)
  - `fecha_nacimiento` (date)
  - `direccion` (text)
  - `telefono` (text)
  - `email` (text)
  - `cargo` (text) - Position
  - `area` (text) - Department
  - `tipo_contrato` (text) - Contract type: indefinido, plazo_fijo, part_time
  - `regimen_laboral` (text) - Labor regime: general, mype, agrario
  - `fecha_ingreso` (date) - Start date
  - `fecha_cese` (date, nullable) - End date
  - `salario_base` (decimal)
  - `is_active` (boolean)
  - `created_at` (timestamptz)
  - `updated_at` (timestamptz)
  
  ### `worker_documents`
  - `id` (uuid, primary key)
  - `worker_id` (uuid, references workers)
  - `document_type` (text) - cv, contrato, certificado, otros
  - `document_name` (text)
  - `document_url` (text)
  - `uploaded_at` (timestamptz)
  
  ### `attendance_records`
  - `id` (uuid, primary key)
  - `worker_id` (uuid, references workers)
  - `fecha` (date)
  - `hora_entrada` (time, nullable)
  - `hora_salida` (time, nullable)
  - `horas_trabajadas` (decimal, nullable)
  - `minutos_tardanza` (integer, default 0)
  - `tipo_registro` (text) - normal, falta, licencia, vacaciones
  - `observaciones` (text, nullable)
  - `created_at` (timestamptz)
  - `updated_at` (timestamptz)
  
  ### `pay_periods`
  - `id` (uuid, primary key)
  - `company_id` (uuid, references companies)
  - `periodo` (text) - Format: YYYY-MM
  - `fecha_inicio` (date)
  - `fecha_fin` (date)
  - `estado` (text) - abierto, cerrado, procesado
  - `created_at` (timestamptz)
  
  ## 2. Security
  
  - Enable RLS on all tables
  - Admin users can access all company data
  - RRHH users can manage workers and attendance for their company
  - Workers can only view their own data
  
  ## 3. Important Notes
  
  - All monetary values use decimal(10,2)
  - DNI and RUC validation should be implemented at application level
  - Follows Peruvian labor law requirements for record keeping
  - Default admin user will be created separately
*/

-- Create companies table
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

-- Create users table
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

-- Create workers table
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

-- Create worker_documents table
CREATE TABLE IF NOT EXISTS worker_documents (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  worker_id uuid NOT NULL REFERENCES workers(id) ON DELETE CASCADE,
  document_type text NOT NULL CHECK (document_type IN ('cv', 'contrato', 'certificado', 'otros')),
  document_name text NOT NULL,
  document_url text NOT NULL,
  uploaded_at timestamptz DEFAULT now()
);

-- Create attendance_records table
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

-- Create pay_periods table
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

-- Enable Row Level Security
ALTER TABLE companies ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE workers ENABLE ROW LEVEL SECURITY;
ALTER TABLE worker_documents ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE pay_periods ENABLE ROW LEVEL SECURITY;

-- RLS Policies for companies
CREATE POLICY "Admins can view all companies"
  ON companies FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  );

CREATE POLICY "Users can view their company"
  ON companies FOR SELECT
  TO authenticated
  USING (
    id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
    )
  );

CREATE POLICY "Admins can insert companies"
  ON companies FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  );

CREATE POLICY "Admins can update companies"
  ON companies FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  );

-- RLS Policies for users
CREATE POLICY "Users can view their own data"
  ON users FOR SELECT
  TO authenticated
  USING (id = auth.uid());

CREATE POLICY "Admins and RRHH can view company users"
  ON users FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins can insert users"
  ON users FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  );

CREATE POLICY "Admins can update users"
  ON users FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM users
      WHERE users.id = auth.uid()
      AND users.role = 'admin'
    )
  );

-- RLS Policies for workers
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

-- RLS Policies for worker_documents
CREATE POLICY "Workers can view their own documents"
  ON worker_documents FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers
      WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins and RRHH can view company worker documents"
  ON worker_documents FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins and RRHH can insert worker documents"
  ON worker_documents FOR INSERT
  TO authenticated
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

-- RLS Policies for attendance_records
CREATE POLICY "Workers can view their own attendance"
  ON attendance_records FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT id FROM workers
      WHERE workers.user_id = auth.uid()
    )
  );

CREATE POLICY "Admins and RRHH can view company attendance"
  ON attendance_records FOR SELECT
  TO authenticated
  USING (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins and RRHH can insert attendance"
  ON attendance_records FOR INSERT
  TO authenticated
  WITH CHECK (
    worker_id IN (
      SELECT w.id FROM workers w
      INNER JOIN users u ON u.company_id = w.company_id
      WHERE u.id = auth.uid()
      AND u.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins and RRHH can update attendance"
  ON attendance_records FOR UPDATE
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

-- RLS Policies for pay_periods
CREATE POLICY "Users can view their company pay periods"
  ON pay_periods FOR SELECT
  TO authenticated
  USING (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
    )
  );

CREATE POLICY "Admins and RRHH can insert pay periods"
  ON pay_periods FOR INSERT
  TO authenticated
  WITH CHECK (
    company_id IN (
      SELECT company_id FROM users
      WHERE users.id = auth.uid()
      AND users.role IN ('admin', 'rrhh')
    )
  );

CREATE POLICY "Admins and RRHH can update pay periods"
  ON pay_periods FOR UPDATE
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

-- Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_users_company_id ON users(company_id);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_workers_company_id ON workers(company_id);
CREATE INDEX IF NOT EXISTS idx_workers_dni ON workers(dni);
CREATE INDEX IF NOT EXISTS idx_workers_is_active ON workers(is_active);
CREATE INDEX IF NOT EXISTS idx_attendance_worker_id ON attendance_records(worker_id);
CREATE INDEX IF NOT EXISTS idx_attendance_fecha ON attendance_records(fecha);
CREATE INDEX IF NOT EXISTS idx_pay_periods_company_id ON pay_periods(company_id);