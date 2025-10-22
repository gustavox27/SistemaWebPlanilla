/*
  # Corregir Políticas RLS de Usuarios
  
  Elimina las políticas recursivas y crea políticas simplificadas que no causan recursión infinita.
  
  ## Cambios
  
  1. Elimina todas las políticas existentes de la tabla users
  2. Crea políticas nuevas sin recursión:
     - Los usuarios pueden ver su propio perfil
     - Los usuarios pueden insertar su propio perfil (para el registro)
     - Los usuarios pueden actualizar su propio perfil
  
  ## Notas
  
  - Se elimina la verificación de roles en las políticas para evitar recursión
  - La seguridad se mantiene porque cada usuario solo puede ver/editar su propio registro
  - Para operaciones administrativas, se usarán consultas con service_role_key
*/

-- Eliminar todas las políticas existentes de users
DROP POLICY IF EXISTS "Users can view their own data" ON users;
DROP POLICY IF EXISTS "Admins and RRHH can view company users" ON users;
DROP POLICY IF EXISTS "Admins can insert users" ON users;
DROP POLICY IF EXISTS "Admins can update users" ON users;

-- Crear política simple para SELECT - usuarios pueden ver su propio perfil
CREATE POLICY "Users can view own profile"
  ON users FOR SELECT
  TO authenticated
  USING (auth.uid() = id);

-- Crear política para INSERT - permitir inserción durante registro
CREATE POLICY "Users can insert own profile"
  ON users FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

-- Crear política para UPDATE - usuarios pueden actualizar su propio perfil
CREATE POLICY "Users can update own profile"
  ON users FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);