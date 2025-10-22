/*
  # Insertar Datos de Prueba Masivos
  
  Inserta 1000 registros de prueba para verificar la operatividad del sistema.
  
  ## Datos Incluidos:
  1. 1000 trabajadores con información completa
  2. Registros de asistencia para cada trabajador
  3. Sistemas de pensiones (AFP/ONP)
  4. Beneficios laborales
  5. Periodos de pago
  6. Detalles de planilla
  7. Vacaciones y solicitudes
  8. Préstamos
  9. Gratificaciones y CTS
  10. Licencias
*/

DO $$
DECLARE
  v_company_id uuid;
  v_worker_id uuid;
  v_counter integer;
  v_pay_period_id uuid;
  v_areas text[] := ARRAY['Contabilidad', 'Recursos Humanos', 'Finanzas', 'Administración', 'Operaciones', 'Ventas', 'Marketing', 'TI', 'Legal', 'Auditoría'];
  v_cargos text[] := ARRAY['Contador', 'Asistente', 'Jefe', 'Gerente', 'Analista', 'Coordinador', 'Supervisor', 'Especialista', 'Auxiliar', 'Director'];
  v_nombres text[] := ARRAY['Juan', 'María', 'Carlos', 'Ana', 'Luis', 'Carmen', 'José', 'Rosa', 'Pedro', 'Lucía', 'Miguel', 'Elena', 'Jorge', 'Patricia', 'Ricardo', 'Isabel', 'Fernando', 'Teresa', 'Antonio', 'Beatriz'];
  v_apellidos text[] := ARRAY['García', 'Rodríguez', 'Martínez', 'López', 'González', 'Pérez', 'Sánchez', 'Ramírez', 'Torres', 'Flores', 'Rivera', 'Gómez', 'Díaz', 'Cruz', 'Morales', 'Reyes', 'Gutiérrez', 'Ortiz', 'Jiménez', 'Hernández'];
  v_dni_base integer;
  v_random_salary decimal;
  v_fecha_ingreso date;
  v_fecha_nacimiento date;
BEGIN
  SELECT id INTO v_company_id FROM companies WHERE ruc = '20123456789';
  
  -- Crear períodos de pago para 2024 y 2025
  FOR v_counter IN 1..12 LOOP
    INSERT INTO pay_periods (company_id, periodo, fecha_inicio, fecha_fin, estado)
    VALUES (
      v_company_id,
      '2024-' || LPAD(v_counter::text, 2, '0'),
      ('2024-' || LPAD(v_counter::text, 2, '0') || '-01')::date,
      (('2024-' || LPAD(v_counter::text, 2, '0') || '-01')::date + interval '1 month' - interval '1 day')::date,
      CASE WHEN v_counter < 10 THEN 'cerrado' ELSE 'abierto' END
    ) ON CONFLICT (company_id, periodo) DO NOTHING;
  END LOOP;
  
  FOR v_counter IN 1..12 LOOP
    INSERT INTO pay_periods (company_id, periodo, fecha_inicio, fecha_fin, estado)
    VALUES (
      v_company_id,
      '2025-' || LPAD(v_counter::text, 2, '0'),
      ('2025-' || LPAD(v_counter::text, 2, '0') || '-01')::date,
      (('2025-' || LPAD(v_counter::text, 2, '0') || '-01')::date + interval '1 month' - interval '1 day')::date,
      CASE WHEN v_counter < 11 THEN 'cerrado' ELSE 'abierto' END
    ) ON CONFLICT (company_id, periodo) DO NOTHING;
  END LOOP;
  
  -- Insertar 1000 trabajadores
  FOR v_counter IN 1..1000 LOOP
    v_dni_base := 10000000 + v_counter;
    v_random_salary := 1025 + (random() * 9000)::decimal(10,2);
    v_fecha_ingreso := '2020-01-01'::date + (random() * 1800)::integer;
    v_fecha_nacimiento := '1970-01-01'::date + (random() * 18250)::integer;
    
    INSERT INTO workers (
      company_id,
      dni,
      nombres,
      apellido_paterno,
      apellido_materno,
      fecha_nacimiento,
      direccion,
      telefono,
      email,
      cargo,
      area,
      tipo_contrato,
      regimen_laboral,
      fecha_ingreso,
      salario_base,
      is_active
    ) VALUES (
      v_company_id,
      v_dni_base::text,
      v_nombres[(v_counter % 20) + 1],
      v_apellidos[(v_counter % 20) + 1],
      v_apellidos[((v_counter + 7) % 20) + 1],
      v_fecha_nacimiento,
      'Av. Los Trabajadores ' || v_counter || ', Lima',
      '+51 9' || LPAD((900000000 + v_counter)::text, 9, '0'),
      'trabajador' || v_counter || '@empresa.com',
      v_cargos[(v_counter % 10) + 1],
      v_areas[(v_counter % 10) + 1],
      CASE WHEN v_counter % 3 = 0 THEN 'plazo_fijo' WHEN v_counter % 5 = 0 THEN 'part_time' ELSE 'indefinido' END,
      CASE WHEN v_counter % 7 = 0 THEN 'mype' WHEN v_counter % 11 = 0 THEN 'agrario' ELSE 'general' END,
      v_fecha_ingreso,
      v_random_salary,
      CASE WHEN v_counter % 50 = 0 THEN false ELSE true END
    )
    RETURNING id INTO v_worker_id;
    
    -- Insertar sistema de pensiones
    INSERT INTO pension_systems (
      worker_id,
      tipo_sistema,
      afp_nombre,
      cuspp,
      tipo_comision,
      fecha_afiliacion
    ) VALUES (
      v_worker_id,
      CASE WHEN v_counter % 4 = 0 THEN 'onp' ELSE 'afp' END,
      CASE 
        WHEN v_counter % 4 = 0 THEN NULL
        WHEN v_counter % 3 = 0 THEN 'prima'
        WHEN v_counter % 3 = 1 THEN 'integra'
        WHEN v_counter % 3 = 2 THEN 'profuturo'
        ELSE 'habitat'
      END,
      CASE WHEN v_counter % 4 != 0 THEN LPAD(v_counter::text, 12, '0') ELSE NULL END,
      CASE WHEN v_counter % 4 != 0 THEN (CASE WHEN v_counter % 2 = 0 THEN 'flujo' ELSE 'mixta' END) ELSE NULL END,
      v_fecha_ingreso
    );
    
    -- Insertar beneficios
    INSERT INTO worker_benefits (
      worker_id,
      tiene_asignacion_familiar,
      num_hijos_menores,
      monto_asignacion_familiar
    ) VALUES (
      v_worker_id,
      CASE WHEN v_counter % 3 = 0 THEN true ELSE false END,
      CASE WHEN v_counter % 3 = 0 THEN (v_counter % 4) + 1 ELSE 0 END,
      CASE WHEN v_counter % 3 = 0 THEN 102.50 ELSE 0 END
    );
    
    -- Insertar registros de asistencia (últimos 30 días)
    FOR v_counter IN 1..30 LOOP
      INSERT INTO attendance_records (
        worker_id,
        fecha,
        hora_entrada,
        hora_salida,
        horas_trabajadas,
        minutos_tardanza,
        tipo_registro
      ) VALUES (
        v_worker_id,
        CURRENT_DATE - v_counter,
        '08:00:00'::time + (random() * interval '30 minutes'),
        '17:00:00'::time + (random() * interval '1 hour'),
        8 + (random() * 2)::decimal(4,2),
        (random() * 15)::integer,
        CASE 
          WHEN random() < 0.05 THEN 'falta'
          WHEN random() < 0.1 THEN 'licencia'
          WHEN random() < 0.15 THEN 'vacaciones'
          ELSE 'normal'
        END
      ) ON CONFLICT (worker_id, fecha) DO NOTHING;
    END LOOP;
    
    -- Insertar vacaciones
    INSERT INTO vacations (
      worker_id,
      anio_correspondiente,
      dias_totales,
      dias_gozados,
      dias_pendientes,
      estado
    ) VALUES (
      v_worker_id,
      2024,
      30,
      (random() * 15)::integer,
      30 - (random() * 15)::integer,
      CASE 
        WHEN random() < 0.3 THEN 'pendiente'
        WHEN random() < 0.6 THEN 'aprobado'
        ELSE 'completado'
      END
    );
    
    -- Insertar préstamos (20% de trabajadores)
    IF v_counter % 5 = 0 THEN
      INSERT INTO loans (
        worker_id,
        tipo_prestamo,
        monto_total,
        num_cuotas,
        monto_cuota,
        cuotas_pagadas,
        saldo_pendiente,
        estado
      ) VALUES (
        v_worker_id,
        CASE WHEN random() < 0.5 THEN 'adelanto' ELSE 'prestamo' END,
        500 + (random() * 4500)::decimal(10,2),
        (3 + (random() * 9)::integer),
        (500 + (random() * 4500)::decimal(10,2)) / (3 + (random() * 9)::integer),
        (random() * 5)::integer,
        (500 + (random() * 4500)::decimal(10,2)) * (0.3 + random() * 0.7),
        'activo'
      );
    END IF;
    
    -- Insertar gratificaciones
    IF v_counter % 2 = 0 THEN
      INSERT INTO bonuses (
        worker_id,
        tipo_bono,
        periodo,
        monto_base,
        bonificacion_extraordinaria,
        total,
        estado
      ) VALUES (
        v_worker_id,
        'gratificacion_julio',
        '2024-07',
        v_random_salary,
        v_random_salary * 0.09,
        v_random_salary * 1.09,
        'pagado'
      );
    END IF;
    
    -- Insertar CTS
    IF v_counter % 3 = 0 THEN
      INSERT INTO cts_records (
        worker_id,
        periodo,
        anio,
        meses_computables,
        dias_computables,
        remuneracion_computable,
        promedio_gratificaciones,
        monto_cts,
        deposito_realizado,
        fecha_deposito,
        entidad_financiera
      ) VALUES (
        v_worker_id,
        'mayo',
        2024,
        6,
        0,
        v_random_salary,
        v_random_salary,
        (v_random_salary * 2) / 12,
        true,
        '2024-05-15',
        CASE 
          WHEN random() < 0.3 THEN 'BCP'
          WHEN random() < 0.6 THEN 'Interbank'
          ELSE 'BBVA'
        END
      );
    END IF;
    
  END LOOP;
  
  -- Insertar detalles de planilla para el último período
  SELECT id INTO v_pay_period_id 
  FROM pay_periods 
  WHERE company_id = v_company_id 
  ORDER BY fecha_inicio DESC 
  LIMIT 1;
  
  INSERT INTO payroll_details (
    pay_period_id,
    worker_id,
    dias_trabajados,
    horas_extras_25,
    total_ingresos,
    total_descuentos,
    neto_pagar,
    aporte_essalud,
    aporte_afp_obligatorio,
    estado
  )
  SELECT 
    v_pay_period_id,
    id,
    30,
    (random() * 10)::decimal(6,2),
    salario_base * 1.15,
    salario_base * 0.15,
    salario_base,
    salario_base * 0.09,
    salario_base * 0.10,
    'aprobado'
  FROM workers 
  WHERE company_id = v_company_id AND is_active = true
  LIMIT 1000;
  
  RAISE NOTICE 'Datos de prueba insertados correctamente: 1000 trabajadores y registros relacionados';
  
END $$;
