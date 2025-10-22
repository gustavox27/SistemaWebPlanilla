import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY;

if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Missing Supabase environment variables');
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);

export type UserRole = 'admin' | 'rrhh' | 'worker';

export interface User {
  id: string;
  email: string;
  full_name: string;
  role: UserRole;
  company_id: string | null;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface Company {
  id: string;
  ruc: string;
  razon_social: string;
  nombre_comercial: string;
  direccion: string;
  telefono: string;
  email: string;
  logo_url: string | null;
  created_at: string;
  updated_at: string;
}

export interface Worker {
  id: string;
  company_id: string;
  user_id: string | null;
  dni: string;
  nombres: string;
  apellido_paterno: string;
  apellido_materno: string;
  fecha_nacimiento: string;
  direccion: string;
  telefono: string;
  email: string;
  cargo: string;
  area: string;
  tipo_contrato: 'indefinido' | 'plazo_fijo' | 'part_time';
  regimen_laboral: 'general' | 'mype' | 'agrario';
  fecha_ingreso: string;
  fecha_cese: string | null;
  salario_base: number;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface AttendanceRecord {
  id: string;
  worker_id: string;
  fecha: string;
  hora_entrada: string | null;
  hora_salida: string | null;
  horas_trabajadas: number | null;
  minutos_tardanza: number;
  tipo_registro: 'normal' | 'falta' | 'licencia' | 'vacaciones';
  observaciones: string | null;
  created_at: string;
  updated_at: string;
}
