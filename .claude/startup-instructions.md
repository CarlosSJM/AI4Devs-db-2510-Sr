# Instrucciones de Arranque - LTI System

## Requisitos Previos
- Node.js instalado
- PostgreSQL instalado y corriendo en puerto 5432
- Docker (opcional, si no tienes PostgreSQL instalado localmente)

## Configuración Inicial (primera vez)

### 1. Base de Datos PostgreSQL

Si usas PostgreSQL local existente:
```bash
# Crear usuario y base de datos
psql -U postgres -h localhost -p 5432 -c "CREATE USER ltidbuser WITH PASSWORD 'D1ymf8wyQEGthFR1E9xhCq';"
psql -U postgres -h localhost -p 5432 -c "CREATE DATABASE ltidb OWNER ltidbuser;"
psql -U postgres -h localhost -p 5432 -c "GRANT ALL PRIVILEGES ON DATABASE ltidb TO ltidbuser;"
psql -U postgres -h localhost -p 5432 -c "ALTER USER ltidbuser CREATEDB;"
```

Si prefieres usar Docker:
```bash
docker-compose up -d
```

### 2. Backend Setup
```bash
cd backend
npm install
npx prisma migrate dev --name init
npm run build
```

### 3. Frontend Setup
```bash
cd frontend
npm install
```

## Arranque de Servicios

Necesitas 2 terminales separadas:

### Terminal 1 - Backend
```bash
cd backend
npm run dev
```
El backend estará disponible en: http://localhost:3010

### Terminal 2 - Frontend
```bash
cd frontend
npm start
```
El frontend estará disponible en: http://localhost:3000

## Verificación

1. Backend health check: `curl http://localhost:3010/`
2. Frontend: Abrir navegador en http://localhost:3000
3. Base de datos: 
   ```bash
   psql -U ltidbuser -d ltidb -h localhost -p 5432 -c "SELECT 1;"
   ```

## Detener Servicios

- Frontend y Backend: `Ctrl+C` en cada terminal
- PostgreSQL Docker (si aplica): `docker-compose down`

## Notas Importantes

- El archivo `.env` del backend ya está configurado con la DATABASE_URL correcta
- Las migraciones de Prisma crean las tablas: Candidate, Education, WorkExperience, Resume
- CORS está configurado para permitir requests desde localhost:3000
- Los archivos subidos se guardan en `backend/uploads/`