# Plan de Testeo Manual - Sistema LTI Expandido

## 1. Preparación del Entorno

### 1.1 Verificación de Conexión
```bash
# Conectar a PGAdmin o usar psql
psql -U ltidbuser -d ltidb -h localhost -p 5432

# Verificar que todas las tablas fueron creadas
\dt

# Verificar estructura de cada tabla
\d+ company
\d+ employee
\d+ position
\d+ interview_flow
\d+ interview_step
\d+ interview_type
\d+ candidate
\d+ application
\d+ interview
```

### 1.2 Verificar Relaciones
```sql
-- Verificar foreign keys
SELECT
    tc.table_name, 
    kcu.column_name, 
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name 
FROM information_schema.table_constraints AS tc 
JOIN information_schema.key_column_usage AS kcu
    ON tc.constraint_name = kcu.constraint_name
JOIN information_schema.constraint_column_usage AS ccu
    ON ccu.constraint_name = tc.constraint_name
WHERE tc.constraint_type = 'FOREIGN KEY';
```

## 2. Inserción de Datos de Prueba

### 2.1 Crear Empresas
```sql
-- Insertar empresas de prueba
INSERT INTO company (name, created_at) VALUES 
('Tech Solutions Inc', NOW()),
('Digital Innovations SA', NOW()),
('Software Masters Ltd', NOW());

-- Verificar
SELECT * FROM company;
```

### 2.2 Crear Empleados
```sql
-- Insertar empleados para cada empresa
INSERT INTO employee (company_id, name, email, role, is_active) VALUES 
(1, 'Juan Pérez', 'juan.perez@techsolutions.com', 'HR Manager', true),
(1, 'María García', 'maria.garcia@techsolutions.com', 'Tech Lead', true),
(1, 'Carlos López', 'carlos.lopez@techsolutions.com', 'Senior Developer', true),
(2, 'Ana Martínez', 'ana.martinez@digitalinnovations.com', 'Recruiter', true),
(2, 'Luis Rodríguez', 'luis.rodriguez@digitalinnovations.com', 'CTO', true);

-- Verificar
SELECT e.*, c.name as company_name 
FROM employee e 
JOIN company c ON e.company_id = c.id;
```

### 2.3 Crear Tipos y Flujos de Entrevista
```sql
-- Tipos de entrevista
INSERT INTO interview_type (name, description) VALUES 
('Phone Screening', 'Initial phone interview to assess basic qualifications'),
('Technical Interview', 'Deep technical assessment with coding challenges'),
('HR Interview', 'Cultural fit and soft skills evaluation'),
('Manager Interview', 'Final interview with hiring manager');

-- Flujos de entrevista
INSERT INTO interview_flow (description) VALUES 
('Standard Developer Flow'),
('Senior Position Flow'),
('Fast Track Flow');

-- Pasos de entrevista
INSERT INTO interview_step (interview_flow_id, interview_type_id, name, order_index) VALUES 
-- Standard Developer Flow
(1, 1, 'Initial Screening', 1),
(1, 2, 'Technical Assessment', 2),
(1, 3, 'HR Round', 3),
(1, 4, 'Final Interview', 4),
-- Senior Position Flow
(2, 1, 'Recruiter Call', 1),
(2, 2, 'Technical Deep Dive', 2),
(2, 2, 'System Design', 3),
(2, 4, 'Leadership Assessment', 4),
-- Fast Track Flow
(3, 1, 'Quick Screening', 1),
(3, 2, 'Technical + Manager', 2);

-- Verificar flujos completos
SELECT 
    if.description as flow,
    is.name as step_name,
    is.order_index,
    it.name as interview_type
FROM interview_flow if
JOIN interview_step is ON if.id = is.interview_flow_id
JOIN interview_type it ON is.interview_type_id = it.id
ORDER BY if.id, is.order_index;
```

### 2.4 Crear Posiciones
```sql
-- Insertar posiciones
INSERT INTO position (
    company_id, interview_flow_id, title, description, status, 
    is_visible, location, job_description, requirements, 
    responsibilities, salary_min, salary_max, employment_type, 
    benefits, application_deadline
) VALUES 
(1, 1, 'Full Stack Developer', 'We are looking for a Full Stack Developer', 
 'open', true, 'Madrid, Spain', 
 'Join our team as a Full Stack Developer working on cutting-edge projects',
 'Experience with React, Node.js, PostgreSQL',
 'Develop and maintain web applications, collaborate with team',
 45000, 65000, 'full_time', 
 'Health insurance, flexible hours, remote work',
 '2024-06-30'),
(1, 2, 'Senior Backend Engineer', 'Senior position for backend systems',
 'open', true, 'Barcelona, Spain',
 'Lead backend development initiatives',
 '5+ years experience, microservices, cloud platforms',
 'Design scalable systems, mentor junior developers',
 70000, 95000, 'full_time',
 'Stock options, health insurance, training budget',
 '2024-07-15'),
(2, 3, 'Frontend Developer', 'React specialist needed',
 'open', true, 'Remote',
 'Create amazing user interfaces',
 'Strong React, TypeScript, CSS skills',
 'Build responsive web applications',
 40000, 55000, 'remote',
 'Full remote, flexible schedule',
 '2024-06-20');

-- Verificar posiciones con sus flujos
SELECT 
    p.title,
    c.name as company,
    if.description as interview_flow,
    p.status,
    p.salary_min,
    p.salary_max
FROM position p
JOIN company c ON p.company_id = c.id
JOIN interview_flow if ON p.interview_flow_id = if.id;
```

### 2.5 Crear Candidatos y Aplicaciones
```sql
-- Usar candidatos existentes o crear nuevos
INSERT INTO candidate (firstName, lastName, email, phone, address) VALUES 
('Roberto', 'Sánchez', 'roberto.sanchez@email.com', '600123456', 'Calle Mayor 1, Madrid'),
('Laura', 'Fernández', 'laura.fernandez@email.com', '600234567', 'Avda Barcelona 25, Barcelona'),
('Pedro', 'Gómez', 'pedro.gomez@email.com', '600345678', 'Plaza España 10, Valencia')
ON CONFLICT (email) DO NOTHING;

-- Crear aplicaciones
INSERT INTO application (position_id, candidate_id, application_date, status, notes) VALUES 
(1, 1, '2024-05-01', 'in_process', 'Strong candidate with good React experience'),
(1, 2, '2024-05-02', 'in_process', 'Impressive portfolio'),
(2, 3, '2024-05-03', 'in_process', 'Senior developer with cloud experience'),
(3, 1, '2024-05-04', 'new', 'Also applied for frontend position');

-- Verificar aplicaciones
SELECT 
    a.id,
    c.firstName || ' ' || c.lastName as candidate_name,
    p.title as position,
    co.name as company,
    a.application_date,
    a.status
FROM application a
JOIN candidate c ON a.candidate_id = c.id
JOIN position p ON a.position_id = p.id
JOIN company co ON p.company_id = co.id;
```

### 2.6 Programar Entrevistas
```sql
-- Programar entrevistas siguiendo el flujo
INSERT INTO interview (
    application_id, interview_step_id, employee_id, 
    interview_date, result, score, notes
) VALUES 
-- Roberto para Full Stack (Application 1, Flow 1)
(1, 1, 1, '2024-05-10 10:00', 'passed', 8, 'Good communication skills'),
(1, 2, 2, '2024-05-15 14:00', 'passed', 9, 'Excellent technical knowledge'),
(1, 3, 1, '2024-05-20 11:00', 'pending', NULL, 'Scheduled for next week'),
-- Laura para Full Stack (Application 2, Flow 1)
(2, 1, 1, '2024-05-11 15:00', 'passed', 9, 'Very enthusiastic'),
(2, 2, 3, '2024-05-16 10:00', 'pending', NULL, 'Technical interview scheduled'),
-- Pedro para Senior Backend (Application 3, Flow 2)
(3, 5, 4, '2024-05-12 09:00', 'passed', 8, 'Good initial impression'),
(3, 6, 5, '2024-05-18 14:00', 'pending', NULL, 'Deep technical assessment');

-- Ver estado de entrevistas
SELECT 
    c.firstName || ' ' || c.lastName as candidate,
    p.title as position,
    is.name as interview_step,
    e.name as interviewer,
    i.interview_date,
    i.result,
    i.score
FROM interview i
JOIN application a ON i.application_id = a.id
JOIN candidate c ON a.candidate_id = c.id
JOIN position p ON a.position_id = p.id
JOIN interview_step is ON i.interview_step_id = is.id
JOIN employee e ON i.employee_id = e.id
ORDER BY c.id, i.interview_date;
```

## 3. Consultas de Verificación

### 3.1 Integridad de Datos
```sql
-- Verificar que no hay posiciones sin flujo de entrevista
SELECT * FROM position WHERE interview_flow_id IS NULL;

-- Verificar que no hay entrevistas sin empleado asignado
SELECT * FROM interview WHERE employee_id IS NULL;

-- Verificar consistencia de fechas
SELECT * FROM interview WHERE interview_date < 
    (SELECT application_date FROM application WHERE id = interview.application_id);
```

### 3.2 Consultas de Negocio
```sql
-- Pipeline de reclutamiento por empresa
SELECT 
    c.name as company,
    p.title as position,
    COUNT(DISTINCT a.id) as total_applications,
    COUNT(DISTINCT CASE WHEN a.status = 'in_process' THEN a.id END) as in_process,
    COUNT(DISTINCT CASE WHEN i.result = 'passed' THEN a.id END) as passed_interviews
FROM company c
JOIN position p ON c.id = p.company_id
LEFT JOIN application a ON p.id = a.position_id
LEFT JOIN interview i ON a.id = i.application_id
GROUP BY c.id, p.id
ORDER BY c.name, p.title;

-- Carga de trabajo por entrevistador
SELECT 
    e.name as interviewer,
    COUNT(*) as total_interviews,
    COUNT(CASE WHEN i.result = 'pending' THEN 1 END) as pending,
    COUNT(CASE WHEN i.interview_date > CURRENT_DATE THEN 1 END) as upcoming
FROM employee e
JOIN interview i ON e.id = i.employee_id
GROUP BY e.id
ORDER BY total_interviews DESC;

-- Efectividad del proceso de selección
SELECT 
    if.description as interview_flow,
    is.name as step_name,
    COUNT(*) as total_interviews,
    COUNT(CASE WHEN i.result = 'passed' THEN 1 END) as passed,
    ROUND(100.0 * COUNT(CASE WHEN i.result = 'passed' THEN 1 END) / COUNT(*), 2) as pass_rate
FROM interview_flow if
JOIN interview_step is ON if.id = is.interview_flow_id
JOIN interview i ON is.id = i.interview_step_id
WHERE i.result IN ('passed', 'failed')
GROUP BY if.id, is.id
ORDER BY if.id, is.order_index;
```

### 3.3 Verificar Índices
```sql
-- Ver uso de índices en una consulta
EXPLAIN ANALYZE
SELECT * FROM application 
WHERE candidate_id = 1 
AND status = 'in_process';

-- Verificar todos los índices
SELECT 
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;
```

## 4. Pruebas de Modificación

### 4.1 Actualizaciones
```sql
-- Actualizar estado de aplicación
UPDATE application 
SET status = 'interview_scheduled' 
WHERE id = 1;

-- Actualizar resultado de entrevista
UPDATE interview 
SET result = 'passed', score = 9, notes = 'Excellent performance'
WHERE id = 3;

-- Cerrar una posición
UPDATE position 
SET status = 'closed', is_visible = false 
WHERE id = 1;
```

### 4.2 Pruebas de Eliminación y Cascada
```sql
-- Intentar eliminar un tipo de entrevista usado (debe fallar)
DELETE FROM interview_type WHERE id = 1;

-- Eliminar una aplicación (debe eliminar sus entrevistas)
DELETE FROM application WHERE id = 4;

-- Verificar cascada
SELECT * FROM interview WHERE application_id = 4;
```

## 5. Checklist de Verificación en PGAdmin

- [ ] Todas las tablas aparecen en el schema public
- [ ] Las claves primarias están marcadas con llave amarilla
- [ ] Las foreign keys muestran relaciones correctas
- [ ] Los índices aparecen bajo cada tabla
- [ ] Los constraints CHECK están visibles
- [ ] Los valores por defecto se muestran en las columnas
- [ ] Las secuencias para IDs autoincrementales existen
- [ ] Los timestamps se actualizan correctamente
- [ ] Las vistas de relaciones muestran el diagrama ERD correcto
- [ ] No hay errores en el log de PostgreSQL

## 6. Escenarios de Prueba End-to-End

### Escenario 1: Proceso completo de contratación
1. Crear nueva empresa
2. Añadir empleados (reclutadores y entrevistadores)
3. Definir flujo de entrevista personalizado
4. Publicar nueva posición
5. Recibir aplicaciones de candidatos
6. Programar entrevistas según el flujo
7. Registrar resultados
8. Cambiar estado de aplicación
9. Cerrar posición

### Escenario 2: Gestión de múltiples posiciones
1. Una empresa con 5+ posiciones abiertas
2. Diferentes flujos para cada tipo de posición
3. Candidatos aplicando a múltiples posiciones
4. Reportes de estado por posición
5. Análisis de carga de entrevistadores

### Escenario 3: Modificaciones y excepciones
1. Cambiar el flujo de una posición activa
2. Reasignar entrevistas a otro empleado
3. Cancelar/reprogramar entrevistas
4. Reactivar una posición cerrada
5. Manejar empleados inactivos