# Prompts para Ejercicio de Base de Datos - Sistema LTI

## Prompt 1: Conversión de ERD a SQL con análisis de normalización

```
Tengo el siguiente diagrama ERD en formato Mermaid para un sistema de reclutamiento. Necesito que lo conviertas a SQL DDL (Data Definition Language) para PostgreSQL, aplicando las mejores prácticas de normalización y diseño de base de datos.

ERD:
erDiagram
     COMPANY {
         int id PK
         string name
     }
     EMPLOYEE {
         int id PK
         int company_id FK
         string name
         string email
         string role
         boolean is_active
     }
     POSITION {
         int id PK
         int company_id FK
         int interview_flow_id FK
         string title
         text description
         string status
         boolean is_visible
         string location
         text job_description
         text requirements
         text responsibilities
         numeric salary_min
         numeric salary_max
         string employment_type
         text benefits
         text company_description
         date application_deadline
         string contact_info
     }
     INTERVIEW_FLOW {
         int id PK
         string description
     }
     INTERVIEW_STEP {
         int id PK
         int interview_flow_id FK
         int interview_type_id FK
         string name
         int order_index
     }
     INTERVIEW_TYPE {
         int id PK
         string name
         text description
     }
     CANDIDATE {
         int id PK
         string firstName
         string lastName
         string email
         string phone
         string address
     }
     APPLICATION {
         int id PK
         int position_id FK
         int candidate_id FK
         date application_date
         string status
         text notes
     }
     INTERVIEW {
         int id PK
         int application_id FK
         int interview_step_id FK
         int employee_id FK
         date interview_date
         string result
         int score
         text notes
     }

     COMPANY ||--o{ EMPLOYEE : employs
     COMPANY ||--o{ POSITION : offers
     POSITION ||--|| INTERVIEW_FLOW : assigns
     INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
     INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
     POSITION ||--o{ APPLICATION : receives
     CANDIDATE ||--o{ APPLICATION : submits
     APPLICATION ||--o{ INTERVIEW : has
     INTERVIEW ||--|| INTERVIEW_STEP : consists_of
     EMPLOYEE ||--o{ INTERVIEW : conducts

Por favor:
1. Genera el script SQL DDL completo con CREATE TABLE statements
2. Define los tipos de datos apropiados (usa VARCHAR con longitudes específicas, TEXT donde corresponda, etc.)
3. Incluye todas las claves primarias y foráneas
4. Añade constraints de CHECK donde sea apropiado (ej: salary_min <= salary_max)
5. Sugiere índices adicionales para optimizar las consultas más comunes
6. Añade timestamps created_at y updated_at donde sea relevante
7. Define valores por defecto donde tenga sentido
8. Asegura la integridad referencial con ON DELETE y ON UPDATE apropiados
9. Revisa si el modelo está en 3NF (Tercera Forma Normal) y sugiere mejoras si es necesario
```

## Prompt 2: Análisis de integración con esquema existente

```
Tengo una base de datos PostgreSQL existente con las siguientes tablas:

- Candidate (id, firstName, lastName, email, phone, address)
- Education (id, institution, title, startDate, endDate, candidateId)
- WorkExperience (id, company, position, description, startDate, endDate, candidateId)
- Resume (id, filePath, fileType, uploadDate, candidateId)

Y necesito integrar las nuevas tablas del ERD anterior. Por favor:

1. Analiza si hay conflictos entre la tabla Candidate existente y la nueva
2. Sugiere una estrategia de migración que preserve los datos existentes
3. Determina si necesitamos renombrar alguna tabla o columna
4. Identifica relaciones que debemos establecer entre las tablas existentes y las nuevas
5. Proporciona el script SQL para la migración considerando que ya tenemos datos en producción
```

## Prompt 3: Generación de modelo Prisma

```
Basándote en el esquema SQL generado anteriormente, necesito crear/actualizar el archivo schema.prisma para incluir todas las nuevas entidades. 

El archivo actual tiene:
[incluir aquí el contenido actual de schema.prisma]

Por favor:
1. Genera los modelos Prisma para todas las nuevas entidades
2. Mantén la consistencia con el estilo existente
3. Define todas las relaciones bidireccionales correctamente
4. Añade los decoradores @map y @@map si los nombres de tablas/columnas difieren
5. Incluye índices con @@index donde sea necesario
6. Usa los tipos de datos apropiados de Prisma
7. Añade validaciones con decoradores como @db.VarChar(n)
8. Considera el uso de enums para campos como status, employment_type, etc.
```

## Prompt 4: Optimización y mejores prácticas

```
Revisa el esquema de base de datos completo para el sistema de reclutamiento y sugiere:

1. Índices adicionales considerando estos casos de uso:
   - Búsqueda de posiciones por empresa y estado
   - Listado de aplicaciones por candidato
   - Consulta de entrevistas por fecha y empleado
   - Búsqueda de candidatos por email

2. Mejoras de normalización:
   - ¿Hay datos redundantes?
   - ¿Se puede mejorar la estructura para evitar anomalías?
   - ¿Hay oportunidades para tablas de lookup?

3. Consideraciones de rendimiento:
   - Particionamiento de tablas si es necesario
   - Estrategias de archivado para datos históricos
   - Optimizaciones específicas de PostgreSQL

4. Seguridad y auditoría:
   - Campos para soft delete (is_deleted, deleted_at)
   - Tracking de cambios (created_by, updated_by)
   - Consideraciones GDPR para datos de candidatos
```

## Prompt 5: Generación de migración Prisma

```
Necesito generar los archivos de migración de Prisma para actualizar la base de datos existente. 

Contexto:
- Ya tenemos datos en las tablas: Candidate, Education, WorkExperience, Resume
- Necesitamos añadir las nuevas tablas sin perder información
- La migración debe ser reversible

Por favor proporciona:
1. Los comandos exactos de Prisma a ejecutar
2. El contenido del archivo migration.sql que debo crear
3. Un script de rollback por si necesitamos revertir
4. Validaciones para verificar que la migración fue exitosa
5. Consideraciones especiales para el ambiente de producción
```

## Prompt 6: Plan de testing y verificación

```
Genera un plan completo de testing manual para verificar que la nueva estructura de base de datos funciona correctamente. Incluye:

1. Scripts SQL de INSERT para datos de prueba que cubran:
   - Una empresa con múltiples empleados
   - Varias posiciones con diferentes flujos de entrevista
   - Candidatos aplicando a diferentes posiciones
   - Entrevistas en diferentes estados

2. Queries SELECT para verificar:
   - Integridad referencial
   - Constraints funcionando correctamente
   - Índices siendo utilizados
   - Joins entre tablas relacionadas

3. Casos de prueba para:
   - Crear un flujo completo desde empresa hasta entrevista
   - Actualizar estados de aplicaciones
   - Eliminar registros y verificar cascadas
   - Búsquedas y filtros comunes

4. Checklist de verificación en PGAdmin
```