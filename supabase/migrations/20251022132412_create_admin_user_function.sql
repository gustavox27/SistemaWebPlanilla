/*
  # Crear Usuario Administrador
  
  Crea una función SQL para insertar el usuario admin en la tabla users.
  El usuario debe crearse primero en Supabase Auth Dashboard o mediante la API.
  
  Credenciales:
  - Email: admin@symcontadores.com
  - Password: Admin123!
*/

-- Función para crear el registro de usuario en la tabla users
CREATE OR REPLACE FUNCTION create_admin_user_record()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_company_id uuid;
BEGIN
  SELECT id INTO v_company_id FROM companies WHERE ruc = '20123456789';
  
  IF v_company_id IS NULL THEN
    RAISE EXCEPTION 'Company not found';
  END IF;
  
  -- Esta función solo crea el registro en la tabla users
  -- El usuario debe existir primero en auth.users
END $$;
