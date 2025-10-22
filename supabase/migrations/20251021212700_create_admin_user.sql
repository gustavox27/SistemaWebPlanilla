/*
  # Crear Usuario Administrador
  
  Crea el usuario administrador del sistema con credenciales predeterminadas.
  
  ## Usuario Admin
  - Email: admin@symcontadores.com
  - Contraseña: Admin123!
  - Rol: admin
  - Empresa: S&M Contadores
  
  ## Notas Importantes
  - Este usuario tiene acceso completo al sistema
  - La contraseña debe ser cambiada después del primer inicio de sesión en producción
*/

-- Insertar usuario en auth.users usando la extensión pgcrypto para hashear la contraseña
INSERT INTO auth.users (
  id,
  instance_id,
  email,
  encrypted_password,
  email_confirmed_at,
  created_at,
  updated_at,
  raw_app_meta_data,
  raw_user_meta_data,
  is_super_admin,
  role,
  aud,
  confirmation_token,
  email_change_token_new,
  recovery_token
)
SELECT
  gen_random_uuid(),
  '00000000-0000-0000-0000-000000000000',
  'admin@symcontadores.com',
  crypt('Admin123!', gen_salt('bf')),
  now(),
  now(),
  now(),
  '{"provider":"email","providers":["email"]}'::jsonb,
  '{"full_name":"Administrador del Sistema"}'::jsonb,
  false,
  'authenticated',
  'authenticated',
  '',
  '',
  ''
WHERE NOT EXISTS (
  SELECT 1 FROM auth.users WHERE email = 'admin@symcontadores.com'
);

-- Insertar perfil de usuario en la tabla users
INSERT INTO users (
  id,
  email,
  full_name,
  role,
  company_id,
  is_active
)
SELECT
  au.id,
  'admin@symcontadores.com',
  'Administrador del Sistema',
  'admin',
  c.id,
  true
FROM auth.users au
CROSS JOIN companies c
WHERE au.email = 'admin@symcontadores.com'
  AND c.ruc = '20123456789'
  AND NOT EXISTS (
    SELECT 1 FROM users WHERE email = 'admin@symcontadores.com'
  );