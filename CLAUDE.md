# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

LTI (Talent Tracking System) is a full-stack recruitment application with:
- **Backend**: Express.js + TypeScript + Prisma ORM + PostgreSQL
- **Frontend**: React + TypeScript + React Bootstrap
- **Architecture**: Monorepo with clean architecture pattern

## Essential Commands

### Database Setup
```bash
# Start PostgreSQL container
docker-compose up -d

# Run Prisma migrations (from backend/)
npx prisma migrate dev

# Generate Prisma client
npm run prisma:generate
```

### Backend Development
```bash
cd backend/

# Development mode with hot reload
npm run dev

# Run tests
npm test

# Build for production
npm run build

# Start production server
npm start
```

### Frontend Development
```bash
cd frontend/

# Development server
npm start

# Build for production
npm run build

# Run tests
npm test
```

### Running a Single Test
```bash
# Backend (from backend/)
npm test -- path/to/test.test.ts

# Frontend (from frontend/)  
npm test -- path/to/test.test.tsx
```

## Architecture

### Backend Structure
The backend follows clean architecture principles with clear separation:

- **Domain Layer** (`src/domain/`): Core business entities (Candidate, Education, WorkExperience, Resume)
- **Application Layer** (`src/application/`): Business logic and services
  - `services/`: Core services (candidateService, fileUploadService)
  - `validators/`: Input validation logic
- **Presentation Layer** (`src/presentation/`): HTTP request handling
  - Controllers handle requests and responses
- **Routes** (`src/routes/`): API endpoint definitions
- **Database**: PostgreSQL with Prisma ORM, migrations in `prisma/`

### Frontend Structure
React application with component-based architecture:
- **Components** (`src/components/`): React components (AddCandidateForm, RecruiterDashboard, FileUploader)
- **Services** (`src/services/`): API client services
- **Routing**: React Router for navigation

### API Endpoints
- `POST /candidates`: Create candidate with full information (education, work experience, resume)
- `POST /upload`: Upload CV files (PDF/DOCX only)

### Database Schema
Four main entities related through Prisma:
- **Candidate**: Core entity with personal information
- **Education**: Many-to-one with Candidate
- **WorkExperience**: Many-to-one with Candidate  
- **Resume**: Many-to-one with Candidate (file uploads stored in `backend/uploads/`)

### Key Integration Points
- Backend runs on port 3010, frontend on port 3000
- CORS configured for localhost:3000
- Prisma client attached to Express request object globally
- File uploads handled with Multer, stored in `uploads/` directory