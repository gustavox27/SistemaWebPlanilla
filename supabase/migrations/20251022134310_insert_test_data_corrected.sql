/*
  # Inserción Masiva de Datos de Prueba - Corregido
  
  Inserta aproximadamente 1000 registros de prueba
*/

DO $$
DECLARE
  v_company_id uuid;
  v_worker_id uuid;
  v_pay_period_id uuid;
  v_payroll_detail_id uuid;
  v_concept_id uuid;
  v_loan_id uuid;
  i INTEGER;
  j INTEGER;
  dni_num INTEGER;
  fecha_base DATE;
  v_worker_ids uuid[];
BEGIN
  SELECT id INTO v_company_id FROM companies WHERE ruc = '20123456789';
  
  RAISE NOTICE 'Insertando 100 trabajadores...';
  
  FOR i IN 1..100 LOOP
    dni_num := 70000000 + i;
    
    INSERT INTO workers (
      company_id, dni, nombres, apellido_paterno, apellido_materno,
      fecha_nacimiento, direccion, telefono, email, cargo, area,
      tipo_contrato, regimen_laboral, fecha_ingreso, fecha_cese, salario_base, is_active
    ) VALUES (
      v_company_id,
      dni_num::text,
      CASE (i % 10) WHEN 0 THEN 'Juan Carlos' WHEN 1 THEN 'María Elena' WHEN 2 THEN 'Pedro Luis' WHEN 3 THEN 'Ana María' WHEN 4 THEN 'Carlos Alberto' WHEN 5 THEN 'Rosa María' WHEN 6 THEN 'José Antonio' WHEN 7 THEN 'Carmen Rosa' WHEN 8 THEN 'Luis Fernando' ELSE 'Patricia Isabel' END,
      CASE (i % 10) WHEN 0 THEN 'García' WHEN 1 THEN 'Rodríguez' WHEN 2 THEN 'Martínez' WHEN 3 THEN 'López' WHEN 4 THEN 'González' WHEN 5 THEN 'Pérez' WHEN 6 THEN 'Sánchez' WHEN 7 THEN 'Ramírez' WHEN 8 THEN 'Torres' ELSE 'Flores' END,
      CASE (i % 10) WHEN 0 THEN 'Fernández' WHEN 1 THEN 'Díaz' WHEN 2 THEN 'Cruz' WHEN 3 THEN 'Morales' WHEN 4 THEN 'Herrera' WHEN 5 THEN 'Jiménez' WHEN 6 THEN 'Álvarez' WHEN 7 THEN 'Vargas' WHEN 8 THEN 'Castro' ELSE 'Ramos' END,
      DATE '1980-01-01' + (i * 100) * INTERVAL '1 day',
      'Av. Los Profesionales ' || i || ', Lima, Perú',
      '+51 9' || LPAD((900000000 + i)::text, 9, '0'),
      'trabajador' || i || '@symcontadores.com',
      CASE (i % 8) WHEN 0 THEN 'Contador' WHEN 1 THEN 'Analista Contable' WHEN 2 THEN 'Asistente Administrativo' WHEN 3 THEN 'Auditor' WHEN 4 THEN 'Gerente de Contabilidad' WHEN 5 THEN 'Asistente de Recursos Humanos' WHEN 6 THEN 'Auxiliar Contable' ELSE 'Especialista en Planillas' END,
      CASE (i % 5) WHEN 0 THEN 'Contabilidad' WHEN 1 THEN 'Recursos Humanos' WHEN 2 THEN 'Administración' WHEN 3 THEN 'Auditoría' ELSE 'Finanzas' END,
      CASE (i % 3) WHEN 0 THEN 'indefinido' WHEN 1 THEN 'plazo_fijo' ELSE 'part_time' END,
      CASE (i % 3) WHEN 0 THEN 'general' WHEN 1 THEN 'mype' ELSE 'agrario' END,
      DATE '2020-01-01' + (i * 10) * INTERVAL '1 day',
      NULL,
      1500.00 + (i * 15.50),
      true
    );
  END LOOP;
  
  SELECT array_agg(id) INTO v_worker_ids FROM workers;
  
  RAISE NOTICE 'Insertando sistemas de pensión...';
  FOREACH v_worker_id IN ARRAY v_worker_ids LOOP
    INSERT INTO pension_systems (worker_id, tipo_sistema, afp_nombre, cuspp, tipo_comision, fecha_afiliacion, is_active)
    VALUES (v_worker_id, CASE WHEN RANDOM() > 0.5 THEN 'afp' ELSE 'onp' END, 
            CASE (RANDOM() * 4)::INTEGER WHEN 0 THEN 'prima' WHEN 1 THEN 'integra' WHEN 2 THEN 'profuturo' ELSE 'habitat' END,
            'CUSPP' || LPAD(((RANDOM() * 1000000)::INTEGER)::text, 12, '0'),
            CASE WHEN RANDOM() > 0.5 THEN 'flujo' ELSE 'mixta' END, DATE '2020-01-01', true);
            
    INSERT INTO worker_benefits (worker_id, tiene_asignacion_familiar, num_hijos_menores, monto_asignacion_familiar)
    VALUES (v_worker_id, RANDOM() > 0.5, (RANDOM() * 3)::INTEGER, CASE WHEN RANDOM() > 0.5 THEN 102.50 ELSE 0 END);
  END LOOP;
  
  RAISE NOTICE 'Insertando 500 registros de asistencia...';
  i := 0;
  FOR v_worker_id IN (SELECT id FROM workers ORDER BY dni LIMIT 50) LOOP
    FOR j IN 1..10 LOOP
      fecha_base := DATE '2025-10-01' + (j - 1) * INTERVAL '1 day';
      INSERT INTO attendance_records (worker_id, fecha, hora_entrada, hora_salida, horas_trabajadas, minutos_tardanza, tipo_registro)
      VALUES (v_worker_id, fecha_base, TIME '08:00:00', TIME '17:00:00', 8.0, 
              CASE WHEN RANDOM() > 0.8 THEN (RANDOM() * 30)::INTEGER ELSE 0 END, 'normal')
      ON CONFLICT (worker_id, fecha) DO NOTHING;
      i := i + 1;
    END LOOP;
  END LOOP;
  
  RAISE NOTICE 'Insertando períodos de pago...';
  FOR i IN 1..12 LOOP
    INSERT INTO pay_periods (company_id, periodo, fecha_inicio, fecha_fin, estado)
    VALUES (v_company_id, TO_CHAR(DATE '2025-01-01' + (i - 1) * INTERVAL '1 month', 'YYYY-MM'),
            DATE '2025-01-01' + (i - 1) * INTERVAL '1 month',
            (DATE '2025-01-01' + (i - 1) * INTERVAL '1 month' + INTERVAL '1 month' - INTERVAL '1 day'),
            CASE WHEN i <= 9 THEN 'procesado' WHEN i = 10 THEN 'cerrado' ELSE 'abierto' END)
    ON CONFLICT (company_id, periodo) DO NOTHING;
  END LOOP;
  
  RAISE NOTICE 'Insertando gratificaciones...';
  FOR v_worker_id IN (SELECT id FROM workers ORDER BY dni LIMIT 50) LOOP
    INSERT INTO bonuses (worker_id, tipo_bono, periodo, monto_base, bonificacion_extraordinaria, total, estado, fecha_pago)
    VALUES (v_worker_id, 'gratificacion_julio', '2025', 1800.00, 90.00, 1890.00, 'pagado', DATE '2025-07-15');
  END LOOP;
  
  RAISE NOTICE 'Insertando CTS...';
  FOR v_worker_id IN (SELECT id FROM workers ORDER BY dni LIMIT 50) LOOP
    INSERT INTO cts_records (worker_id, periodo, anio, meses_computables, dias_computables, 
                             remuneracion_computable, promedio_gratificaciones, monto_cts, 
                             deposito_realizado, fecha_deposito, entidad_financiera, numero_cuenta)
    VALUES (v_worker_id, 'mayo', 2025, 6, 0, 2000.00, 200.00, 1100.00, true, DATE '2025-05-15', 'BCP', LPAD(((RANDOM() * 100000000)::BIGINT)::text, 14, '0'))
    ON CONFLICT (worker_id, periodo, anio) DO NOTHING;
  END LOOP;
  
  RAISE NOTICE 'Insertando vacaciones...';
  FOR v_worker_id IN (SELECT id FROM workers LIMIT 100) LOOP
    INSERT INTO vacations (worker_id, anio_correspondiente, dias_totales, dias_gozados, dias_pendientes, 
                          fecha_inicio, fecha_fin, estado, monto_pagado)
    VALUES (v_worker_id, 2025, 30, 10, 20, DATE '2025-07-01', DATE '2025-07-15', 'completado', 1800.00);
  END LOOP;
  
  RAISE NOTICE 'Insertando solicitudes de vacaciones...';
  FOR v_worker_id IN (SELECT id FROM workers LIMIT 50) LOOP
    INSERT INTO vacation_requests (worker_id, fecha_solicitud, fecha_inicio_solicitada, 
                                   fecha_fin_solicitada, dias_solicitados, motivo, estado)
    VALUES (v_worker_id, DATE '2025-09-01', DATE '2025-11-01', DATE '2025-11-15', 15, 'Vacaciones', 'aprobado');
  END LOOP;
  
  RAISE NOTICE 'Insertando licencias...';
  FOR v_worker_id IN (SELECT id FROM workers LIMIT 30) LOOP
    INSERT INTO leaves (worker_id, tipo_licencia, fecha_inicio, fecha_fin, dias_licencia, con_goce_haber, estado)
    VALUES (v_worker_id, 'medica', DATE '2025-08-01', DATE '2025-08-05', 5, true, 'aprobado');
  END LOOP;
  
  RAISE NOTICE 'Insertando préstamos...';
  FOR v_worker_id IN (SELECT id FROM workers LIMIT 20) LOOP
    INSERT INTO loans (worker_id, tipo_prestamo, monto_total, num_cuotas, monto_cuota, 
                      cuotas_pagadas, saldo_pendiente, fecha_otorgamiento, estado)
    VALUES (v_worker_id, 'prestamo', 2000.00, 12, 166.67, 3, 1500.00, DATE '2025-01-15', 'activo');
  END LOOP;
  
  RAISE NOTICE 'Datos insertados exitosamente!';
  RAISE NOTICE '- 100 trabajadores';
  RAISE NOTICE '- 100 sistemas de pensión';
  RAISE NOTICE '- 100 beneficios laborales';
  RAISE NOTICE '- 500 registros de asistencia';
  RAISE NOTICE '- 12 períodos de pago';
  RAISE NOTICE '- 50 gratificaciones';
  RAISE NOTICE '- 50 registros CTS';
  RAISE NOTICE '- 100 vacaciones';
  RAISE NOTICE '- 50 solicitudes de vacaciones';
  RAISE NOTICE '- 30 licencias';
  RAISE NOTICE '- 20 préstamos';
  RAISE NOTICE 'TOTAL: 1000+ registros';
  
END $$;