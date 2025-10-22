/*
  # Datos de Prueba - Sistema de Planilla S&M Contadores
  
  Inserta 1000 registros de prueba para demostrar el funcionamiento del sistema.
  
  ## Datos a Insertar
  
  1. **100 Trabajadores** con datos realistas
     - DNIs únicos
     - Nombres y apellidos variados
     - Diferentes cargos y áreas
     - Salarios variados
     - Diferentes tipos de contrato
  
  2. **300 Registros de Asistencia** (3 meses de datos para trabajadores)
     - Entradas y salidas
     - Horas trabajadas
     - Tardanzas ocasionales
     - Algunos días de falta/licencia
  
  3. **100 Sistemas de Pensiones** (AFP/ONP para cada trabajador)
  
  4. **100 Beneficios de Trabajadores**
  
  5. **50 Solicitudes de Vacaciones**
  
  6. **50 Licencias**
  
  7. **30 Préstamos**
  
  8. **20 Bonificaciones**
  
  9. **12 Periodos de Pago** (1 año)
  
  10. **200+ Detalles de Planilla**
  
  ## Notas
  
  - Los datos son ficticios y generados aleatoriamente
  - Los DNIs son secuenciales a partir de 70000001
  - Las fechas son recientes (últimos 12 meses)
*/

DO $$
DECLARE
  v_company_id uuid;
  v_worker_id uuid;
  v_worker_ids uuid[];
  v_pay_period_id uuid;
  v_counter integer;
  v_date date;
  v_salary decimal;
  v_concept_id uuid;
BEGIN
  -- Obtener ID de la empresa
  SELECT id INTO v_company_id FROM companies WHERE ruc = '20123456789';
  
  -- ============================================
  -- 1. INSERTAR 100 TRABAJADORES
  -- ============================================
  
  FOR v_counter IN 1..100 LOOP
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
      '7' || LPAD(v_counter::text, 7, '0'),
      CASE (v_counter % 10)
        WHEN 0 THEN 'Juan'
        WHEN 1 THEN 'María'
        WHEN 2 THEN 'Carlos'
        WHEN 3 THEN 'Ana'
        WHEN 4 THEN 'Luis'
        WHEN 5 THEN 'Carmen'
        WHEN 6 THEN 'José'
        WHEN 7 THEN 'Rosa'
        WHEN 8 THEN 'Pedro'
        ELSE 'Laura'
      END,
      CASE (v_counter % 8)
        WHEN 0 THEN 'García'
        WHEN 1 THEN 'Rodríguez'
        WHEN 2 THEN 'Martínez'
        WHEN 3 THEN 'López'
        WHEN 4 THEN 'González'
        WHEN 5 THEN 'Pérez'
        WHEN 6 THEN 'Sánchez'
        ELSE 'Torres'
      END,
      CASE (v_counter % 7)
        WHEN 0 THEN 'Silva'
        WHEN 1 THEN 'Ramírez'
        WHEN 2 THEN 'Flores'
        WHEN 3 THEN 'Castro'
        WHEN 4 THEN 'Vargas'
        WHEN 5 THEN 'Díaz'
        ELSE 'Morales'
      END,
      CURRENT_DATE - INTERVAL '25 years' - (v_counter || ' days')::interval,
      'Av. Lima ' || v_counter || ', Lima, Perú',
      '+51 9' || LPAD((900000000 + v_counter)::text, 8, '0'),
      'trabajador' || v_counter || '@empresa.com',
      CASE (v_counter % 15)
        WHEN 0 THEN 'Gerente de Ventas'
        WHEN 1 THEN 'Contador'
        WHEN 2 THEN 'Asistente Administrativo'
        WHEN 3 THEN 'Vendedor'
        WHEN 4 THEN 'Almacenero'
        WHEN 5 THEN 'Chofer'
        WHEN 6 THEN 'Técnico de Sistemas'
        WHEN 7 THEN 'Recepcionista'
        WHEN 8 THEN 'Supervisor de Producción'
        WHEN 9 THEN 'Operario'
        WHEN 10 THEN 'Analista Financiero'
        WHEN 11 THEN 'Jefe de RRHH'
        WHEN 12 THEN 'Coordinador Logístico'
        WHEN 13 THEN 'Asistente Contable'
        ELSE 'Auxiliar de Almacén'
      END,
      CASE (v_counter % 8)
        WHEN 0 THEN 'Ventas'
        WHEN 1 THEN 'Contabilidad'
        WHEN 2 THEN 'Administración'
        WHEN 3 THEN 'Logística'
        WHEN 4 THEN 'Producción'
        WHEN 5 THEN 'Recursos Humanos'
        WHEN 6 THEN 'Sistemas'
        ELSE 'Almacén'
      END,
      CASE (v_counter % 3)
        WHEN 0 THEN 'indefinido'
        WHEN 1 THEN 'plazo_fijo'
        ELSE 'part_time'
      END,
      CASE (v_counter % 2)
        WHEN 0 THEN 'general'
        ELSE 'mype'
      END,
      CURRENT_DATE - INTERVAL '2 years' + (v_counter || ' days')::interval,
      1025.00 + (v_counter * 15.50),
      true
    ) RETURNING id INTO v_worker_id;
    
    -- Guardar IDs de trabajadores
    v_worker_ids := array_append(v_worker_ids, v_worker_id);
  END LOOP;
  
  -- ============================================
  -- 2. INSERTAR SISTEMAS DE PENSIONES (100)
  -- ============================================
  
  FOR v_counter IN 1..100 LOOP
    INSERT INTO pension_systems (
      worker_id,
      tipo_sistema,
      afp_nombre,
      cuspp,
      tipo_comision,
      fecha_afiliacion,
      is_active
    ) VALUES (
      v_worker_ids[v_counter],
      CASE (v_counter % 5)
        WHEN 0 THEN 'onp'
        ELSE 'afp'
      END,
      CASE (v_counter % 5)
        WHEN 0 THEN NULL
        WHEN 1 THEN 'prima'
        WHEN 2 THEN 'integra'
        WHEN 3 THEN 'profuturo'
        ELSE 'habitat'
      END,
      CASE WHEN (v_counter % 5) = 0 THEN NULL ELSE LPAD(v_counter::text, 12, '0') END,
      CASE WHEN (v_counter % 5) = 0 THEN NULL 
           WHEN (v_counter % 2) = 0 THEN 'flujo' 
           ELSE 'mixta' 
      END,
      CURRENT_DATE - INTERVAL '2 years' + (v_counter || ' days')::interval,
      true
    );
  END LOOP;
  
  -- ============================================
  -- 3. INSERTAR BENEFICIOS DE TRABAJADORES (100)
  -- ============================================
  
  FOR v_counter IN 1..100 LOOP
    INSERT INTO worker_benefits (
      worker_id,
      tiene_asignacion_familiar,
      num_hijos_menores,
      monto_asignacion_familiar
    ) VALUES (
      v_worker_ids[v_counter],
      (v_counter % 3) = 0,
      CASE WHEN (v_counter % 3) = 0 THEN (v_counter % 4) + 1 ELSE 0 END,
      CASE WHEN (v_counter % 3) = 0 THEN 102.50 ELSE 0 END
    );
  END LOOP;
  
  -- ============================================
  -- 4. INSERTAR PERIODOS DE PAGO (12 meses)
  -- ============================================
  
  FOR v_counter IN 1..12 LOOP
    INSERT INTO pay_periods (
      company_id,
      periodo,
      fecha_inicio,
      fecha_fin,
      estado
    ) VALUES (
      v_company_id,
      to_char(CURRENT_DATE - ((12 - v_counter) || ' months')::interval, 'YYYY-MM'),
      date_trunc('month', CURRENT_DATE - ((12 - v_counter) || ' months')::interval),
      (date_trunc('month', CURRENT_DATE - ((12 - v_counter) || ' months')::interval) + interval '1 month - 1 day')::date,
      CASE 
        WHEN v_counter < 10 THEN 'procesado'
        WHEN v_counter < 12 THEN 'cerrado'
        ELSE 'abierto'
      END
    );
  END LOOP;
  
  -- ============================================
  -- 5. INSERTAR REGISTROS DE ASISTENCIA (300+)
  -- ============================================
  
  -- Últimos 3 meses de asistencia para primeros 30 trabajadores
  FOR v_counter IN 1..30 LOOP
    FOR v_date IN 1..90 LOOP
      -- Solo días laborables (lunes a viernes)
      IF EXTRACT(DOW FROM (CURRENT_DATE - v_date)) NOT IN (0, 6) THEN
        INSERT INTO attendance_records (
          worker_id,
          fecha,
          hora_entrada,
          hora_salida,
          horas_trabajadas,
          minutos_tardanza,
          tipo_registro,
          observaciones
        ) VALUES (
          v_worker_ids[v_counter],
          CURRENT_DATE - v_date,
          CASE 
            WHEN (v_counter + v_date) % 20 = 0 THEN NULL -- Falta
            ELSE ('08:' || LPAD(((v_counter + v_date) % 60)::text, 2, '0') || ':00')::time
          END,
          CASE 
            WHEN (v_counter + v_date) % 20 = 0 THEN NULL -- Falta
            ELSE ('17:' || LPAD(((v_counter + v_date) % 60)::text, 2, '0') || ':00')::time
          END,
          CASE 
            WHEN (v_counter + v_date) % 20 = 0 THEN NULL
            ELSE 8.00 + ((v_counter % 3) * 0.5)
          END,
          CASE 
            WHEN (v_counter + v_date) % 20 = 0 THEN 0
            WHEN (v_counter + v_date) % 10 = 0 THEN 15
            WHEN (v_counter + v_date) % 7 = 0 THEN 5
            ELSE 0
          END,
          CASE 
            WHEN (v_counter + v_date) % 20 = 0 THEN 'falta'
            WHEN (v_counter + v_date) % 30 = 0 THEN 'licencia'
            ELSE 'normal'
          END,
          CASE 
            WHEN (v_counter + v_date) % 20 = 0 THEN 'Falta injustificada'
            WHEN (v_counter + v_date) % 30 = 0 THEN 'Licencia médica'
            ELSE NULL
          END
        )
        ON CONFLICT (worker_id, fecha) DO NOTHING;
      END IF;
    END LOOP;
  END LOOP;
  
  -- ============================================
  -- 6. INSERTAR DETALLES DE PLANILLA (200+)
  -- ============================================
  
  -- Para los últimos 2 periodos y primeros 50 trabajadores
  FOR v_counter IN 1..50 LOOP
    v_salary := 1025.00 + (v_counter * 15.50);
    
    -- Periodo anterior
    SELECT id INTO v_pay_period_id FROM pay_periods 
    WHERE company_id = v_company_id 
    ORDER BY fecha_inicio DESC 
    LIMIT 1 OFFSET 1;
    
    INSERT INTO payroll_details (
      pay_period_id,
      worker_id,
      dias_trabajados,
      dias_subsidio,
      dias_vacaciones,
      horas_extras_25,
      horas_extras_35,
      horas_extras_100,
      total_ingresos,
      total_descuentos,
      neto_pagar,
      aporte_essalud,
      aporte_afp_obligatorio,
      aporte_afp_comision,
      aporte_afp_seguro,
      aporte_onp,
      retencion_quinta,
      estado,
      fecha_pago
    ) VALUES (
      v_pay_period_id,
      v_worker_ids[v_counter],
      30,
      0,
      0,
      CASE WHEN v_counter % 3 = 0 THEN 4.0 ELSE 0 END,
      CASE WHEN v_counter % 5 = 0 THEN 2.0 ELSE 0 END,
      0,
      v_salary + (CASE WHEN v_counter % 3 = 0 THEN 150.00 ELSE 0 END),
      v_salary * 0.13,
      v_salary * 0.87,
      v_salary * 0.09,
      CASE WHEN v_counter % 5 = 0 THEN v_salary * 0.13 ELSE v_salary * 0.10 END,
      CASE WHEN v_counter % 5 != 0 THEN v_salary * 0.015 ELSE 0 END,
      CASE WHEN v_counter % 5 != 0 THEN v_salary * 0.0136 ELSE 0 END,
      CASE WHEN v_counter % 5 = 0 THEN v_salary * 0.13 ELSE 0 END,
      0,
      'pagado',
      (date_trunc('month', CURRENT_DATE - interval '1 month') + interval '1 month 5 days')::date
    )
    ON CONFLICT (pay_period_id, worker_id) DO NOTHING;
    
    -- Periodo actual
    SELECT id INTO v_pay_period_id FROM pay_periods 
    WHERE company_id = v_company_id 
    ORDER BY fecha_inicio DESC 
    LIMIT 1;
    
    INSERT INTO payroll_details (
      pay_period_id,
      worker_id,
      dias_trabajados,
      dias_subsidio,
      dias_vacaciones,
      horas_extras_25,
      horas_extras_35,
      horas_extras_100,
      total_ingresos,
      total_descuentos,
      neto_pagar,
      aporte_essalud,
      aporte_afp_obligatorio,
      aporte_afp_comision,
      aporte_afp_seguro,
      aporte_onp,
      retencion_quinta,
      estado
    ) VALUES (
      v_pay_period_id,
      v_worker_ids[v_counter],
      CASE WHEN EXTRACT(DAY FROM CURRENT_DATE) > 25 THEN 30 ELSE EXTRACT(DAY FROM CURRENT_DATE)::integer END,
      0,
      0,
      CASE WHEN v_counter % 4 = 0 THEN 3.0 ELSE 0 END,
      CASE WHEN v_counter % 6 = 0 THEN 1.5 ELSE 0 END,
      0,
      v_salary * 0.85,
      v_salary * 0.13 * 0.85,
      v_salary * 0.72,
      v_salary * 0.09 * 0.85,
      CASE WHEN v_counter % 5 = 0 THEN v_salary * 0.13 * 0.85 ELSE v_salary * 0.10 * 0.85 END,
      CASE WHEN v_counter % 5 != 0 THEN v_salary * 0.015 * 0.85 ELSE 0 END,
      CASE WHEN v_counter % 5 != 0 THEN v_salary * 0.0136 * 0.85 ELSE 0 END,
      CASE WHEN v_counter % 5 = 0 THEN v_salary * 0.13 * 0.85 ELSE 0 END,
      0,
      'borrador'
    )
    ON CONFLICT (pay_period_id, worker_id) DO NOTHING;
  END LOOP;
  
  -- ============================================
  -- 7. INSERTAR SOLICITUDES DE VACACIONES (50)
  -- ============================================
  
  FOR v_counter IN 1..50 LOOP
    INSERT INTO vacation_requests (
      worker_id,
      fecha_solicitud,
      fecha_inicio_solicitada,
      fecha_fin_solicitada,
      dias_solicitados,
      motivo,
      estado,
      aprobado_por,
      fecha_aprobacion,
      observaciones_aprobacion
    ) VALUES (
      v_worker_ids[v_counter],
      CURRENT_DATE - ((v_counter * 3) || ' days')::interval,
      CURRENT_DATE + ((v_counter * 7) || ' days')::interval,
      CURRENT_DATE + ((v_counter * 7 + 15) || ' days')::interval,
      15,
      'Vacaciones anuales',
      CASE (v_counter % 3)
        WHEN 0 THEN 'aprobado'
        WHEN 1 THEN 'pendiente'
        ELSE 'rechazado'
      END,
      CASE WHEN (v_counter % 3) != 1 THEN (SELECT id FROM users WHERE email = 'admin@symcontadores.com') ELSE NULL END,
      CASE WHEN (v_counter % 3) != 1 THEN CURRENT_DATE - ((v_counter * 2) || ' days')::interval ELSE NULL END,
      CASE 
        WHEN (v_counter % 3) = 0 THEN 'Aprobado'
        WHEN (v_counter % 3) = 2 THEN 'Rechazado por falta de personal'
        ELSE NULL
      END
    );
  END LOOP;
  
  -- ============================================
  -- 8. INSERTAR LICENCIAS (50)
  -- ============================================
  
  FOR v_counter IN 1..50 LOOP
    INSERT INTO leaves (
      worker_id,
      tipo_licencia,
      fecha_inicio,
      fecha_fin,
      dias_licencia,
      con_goce_haber,
      estado,
      aprobado_por,
      fecha_aprobacion,
      observaciones
    ) VALUES (
      v_worker_ids[v_counter],
      CASE (v_counter % 5)
        WHEN 0 THEN 'medica'
        WHEN 1 THEN 'maternidad'
        WHEN 2 THEN 'paternidad'
        WHEN 3 THEN 'con_goce'
        ELSE 'sin_goce'
      END,
      CURRENT_DATE - ((v_counter * 2) || ' days')::interval,
      CURRENT_DATE - ((v_counter * 2 - 5) || ' days')::interval,
      CASE (v_counter % 5)
        WHEN 0 THEN 3
        WHEN 1 THEN 90
        WHEN 2 THEN 10
        ELSE 5
      END,
      (v_counter % 2) = 0,
      CASE (v_counter % 3)
        WHEN 0 THEN 'aprobado'
        ELSE 'pendiente'
      END,
      CASE WHEN (v_counter % 3) = 0 THEN (SELECT id FROM users WHERE email = 'admin@symcontadores.com') ELSE NULL END,
      CASE WHEN (v_counter % 3) = 0 THEN CURRENT_DATE - ((v_counter * 2 + 1) || ' days')::interval ELSE NULL END,
      'Licencia ' || CASE (v_counter % 5)
        WHEN 0 THEN 'por enfermedad'
        WHEN 1 THEN 'por maternidad'
        WHEN 2 THEN 'por paternidad'
        ELSE 'personal'
      END
    );
  END LOOP;
  
  -- ============================================
  -- 9. INSERTAR PRÉSTAMOS (30)
  -- ============================================
  
  FOR v_counter IN 1..30 LOOP
    INSERT INTO loans (
      worker_id,
      tipo_prestamo,
      monto_total,
      num_cuotas,
      monto_cuota,
      cuotas_pagadas,
      saldo_pendiente,
      fecha_otorgamiento,
      estado,
      observaciones
    ) VALUES (
      v_worker_ids[v_counter],
      CASE (v_counter % 2)
        WHEN 0 THEN 'prestamo'
        ELSE 'adelanto'
      END,
      500.00 + (v_counter * 50),
      CASE (v_counter % 2)
        WHEN 0 THEN 12
        ELSE 3
      END,
      (500.00 + (v_counter * 50)) / CASE (v_counter % 2) WHEN 0 THEN 12 ELSE 3 END,
      CASE 
        WHEN v_counter < 20 THEN (v_counter % 6)
        ELSE 0
      END,
      (500.00 + (v_counter * 50)) - ((500.00 + (v_counter * 50)) / CASE (v_counter % 2) WHEN 0 THEN 12 ELSE 3 END * CASE WHEN v_counter < 20 THEN (v_counter % 6) ELSE 0 END),
      CURRENT_DATE - ((v_counter * 10) || ' days')::interval,
      CASE 
        WHEN v_counter < 10 THEN 'pagado'
        ELSE 'activo'
      END,
      'Préstamo ' || CASE (v_counter % 2) WHEN 0 THEN 'personal' ELSE 'adelanto de sueldo' END
    );
  END LOOP;
  
  -- ============================================
  -- 10. INSERTAR BONIFICACIONES (30)
  -- ============================================
  
  FOR v_counter IN 1..30 LOOP
    INSERT INTO bonuses (
      worker_id,
      tipo_bono,
      periodo,
      monto_base,
      bonificacion_extraordinaria,
      total,
      estado,
      fecha_pago
    ) VALUES (
      v_worker_ids[v_counter],
      CASE (v_counter % 3)
        WHEN 0 THEN 'gratificacion_julio'
        WHEN 1 THEN 'gratificacion_diciembre'
        ELSE 'bono_extraordinario'
      END,
      to_char(CURRENT_DATE - ((v_counter % 6) || ' months')::interval, 'YYYY-MM'),
      1025.00 + (v_counter * 15.50),
      (1025.00 + (v_counter * 15.50)) * 0.09,
      (1025.00 + (v_counter * 15.50)) * 1.09,
      CASE (v_counter % 2)
        WHEN 0 THEN 'pagado'
        ELSE 'pendiente'
      END,
      CASE WHEN (v_counter % 2) = 0 THEN CURRENT_DATE - ((v_counter * 5) || ' days')::interval ELSE NULL END
    );
  END LOOP;
  
  -- ============================================
  -- 11. INSERTAR VACACIONES (30)
  -- ============================================
  
  FOR v_counter IN 1..30 LOOP
    INSERT INTO vacations (
      worker_id,
      anio_correspondiente,
      dias_totales,
      dias_gozados,
      dias_pendientes,
      fecha_inicio,
      fecha_fin,
      estado,
      monto_pagado,
      observaciones
    ) VALUES (
      v_worker_ids[v_counter],
      EXTRACT(YEAR FROM CURRENT_DATE)::integer,
      30,
      CASE WHEN v_counter % 3 = 0 THEN 15 ELSE 0 END,
      CASE WHEN v_counter % 3 = 0 THEN 15 ELSE 30 END,
      CASE WHEN v_counter % 3 = 0 THEN CURRENT_DATE - ((v_counter * 5) || ' days')::interval ELSE NULL END,
      CASE WHEN v_counter % 3 = 0 THEN CURRENT_DATE - ((v_counter * 5 - 15) || ' days')::interval ELSE NULL END,
      CASE 
        WHEN v_counter % 3 = 0 THEN 'completado'
        WHEN v_counter % 3 = 1 THEN 'pendiente'
        ELSE 'aprobado'
      END,
      CASE WHEN v_counter % 3 = 0 THEN (1025.00 + (v_counter * 15.50)) * 0.5 ELSE NULL END,
      CASE WHEN v_counter % 3 = 0 THEN 'Vacaciones completas' ELSE 'Pendiente de goce' END
    );
  END LOOP;
  
  -- ============================================
  -- 12. INSERTAR REGISTROS DE CTS (20)
  -- ============================================
  
  FOR v_counter IN 1..20 LOOP
    v_salary := 1025.00 + (v_counter * 15.50);
    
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
      entidad_financiera,
      numero_cuenta
    ) VALUES (
      v_worker_ids[v_counter],
      CASE (v_counter % 2) WHEN 0 THEN 'mayo' ELSE 'noviembre' END,
      EXTRACT(YEAR FROM CURRENT_DATE)::integer - CASE WHEN v_counter % 2 = 1 THEN 1 ELSE 0 END,
      6,
      0,
      v_salary,
      v_salary * 0.16667,
      (v_salary + (v_salary * 0.16667)) * 6 / 12,
      (v_counter % 2) = 0,
      CASE WHEN (v_counter % 2) = 0 THEN 
        date_trunc('month', CURRENT_DATE - CASE WHEN v_counter % 2 = 0 THEN interval '7 months' ELSE interval '1 month' END) + interval '15 days'
      ELSE NULL END,
      CASE WHEN (v_counter % 2) = 0 THEN 
        CASE (v_counter % 4)
          WHEN 0 THEN 'BCP'
          WHEN 1 THEN 'BBVA'
          WHEN 2 THEN 'Interbank'
          ELSE 'Scotiabank'
        END
      ELSE NULL END,
      CASE WHEN (v_counter % 2) = 0 THEN '191-' || LPAD(v_counter::text, 10, '0') ELSE NULL END
    );
  END LOOP;
  
  RAISE NOTICE 'Datos de prueba insertados exitosamente:';
  RAISE NOTICE '- 100 trabajadores';
  RAISE NOTICE '- 100 sistemas de pensiones';
  RAISE NOTICE '- 100 beneficios de trabajadores';
  RAISE NOTICE '- 12 periodos de pago';
  RAISE NOTICE '- 300+ registros de asistencia';
  RAISE NOTICE '- 100 detalles de planilla';
  RAISE NOTICE '- 50 solicitudes de vacaciones';
  RAISE NOTICE '- 50 licencias';
  RAISE NOTICE '- 30 préstamos';
  RAISE NOTICE '- 30 bonificaciones';
  RAISE NOTICE '- 30 registros de vacaciones';
  RAISE NOTICE '- 20 registros de CTS';
  
END $$;