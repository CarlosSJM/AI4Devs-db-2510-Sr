-- =====================================================
-- LTI SYSTEM MIGRATION - ADAPTED TO CURRENT SCHEMA
-- Date: 2025-01-08
-- Description: Add recruitment system preserving existing PascalCase tables
-- =====================================================

-- =====================================================
-- PHASE 1: EXTEND EXISTING TABLES (Safe - Data Preserved)
-- =====================================================

-- Add timestamps and soft delete to Candidate table
ALTER TABLE "Candidate" 
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- Add timestamps and soft delete to Education table
ALTER TABLE "Education"
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- Add timestamps and soft delete to WorkExperience table
ALTER TABLE "WorkExperience"
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- Add timestamps and soft delete to Resume table
ALTER TABLE "Resume"
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- =====================================================
-- PHASE 2: CREATE MISSING TABLES
-- =====================================================

-- Application table
CREATE TABLE application (
    id SERIAL PRIMARY KEY,
    position_id INTEGER NOT NULL,
    candidate_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    status VARCHAR(50) DEFAULT 'applied',
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT application_position_fk FOREIGN KEY (position_id) 
        REFERENCES position(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT application_candidate_fk FOREIGN KEY (candidate_id) 
        REFERENCES "Candidate"(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT application_unique UNIQUE (position_id, candidate_id, is_deleted)
);

-- Interview table
CREATE TABLE interview (
    id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL,
    interview_step_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    interview_date DATE NOT NULL,
    result VARCHAR(50),
    score INTEGER,
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT interview_application_fk FOREIGN KEY (application_id) 
        REFERENCES application(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT interview_step_fk FOREIGN KEY (interview_step_id) 
        REFERENCES interview_step(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT interview_employee_fk FOREIGN KEY (employee_id) 
        REFERENCES employee(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- =====================================================
-- PHASE 3: CREATE INDEXES (Performance Optimization)
-- =====================================================

-- Basic indexes for core functionality
CREATE INDEX idx_candidate_email ON "Candidate"(email);
CREATE INDEX idx_education_candidate ON Education("candidateId");
CREATE INDEX idx_work_experience_candidate ON "WorkExperience"("candidateId");
CREATE INDEX idx_resume_candidate ON "Resume"("candidateId");
CREATE INDEX idx_employee_company ON employee(company_id);
CREATE INDEX idx_application_position ON application(position_id);
CREATE INDEX idx_application_candidate_new ON application(candidate_id);
CREATE INDEX idx_interview_application_new ON interview(application_id);
CREATE INDEX idx_interview_employee ON interview(employee_id);

-- =====================================================
-- PHASE 4: CREATE UPDATED_AT TRIGGER FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply triggers to all tables with updated_at
CREATE TRIGGER update_candidate_updated_at BEFORE UPDATE ON "Candidate"
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_education_updated_at BEFORE UPDATE ON "Education"
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_work_experience_updated_at BEFORE UPDATE ON "WorkExperience"
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_resume_updated_at BEFORE UPDATE ON "Resume"
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_company_updated_at BEFORE UPDATE ON company
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_employee_updated_at BEFORE UPDATE ON employee
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_type_updated_at BEFORE UPDATE ON interview_type
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_flow_updated_at BEFORE UPDATE ON interview_flow
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_step_updated_at BEFORE UPDATE ON interview_step
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_position_updated_at BEFORE UPDATE ON position
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_application_updated_at BEFORE UPDATE ON application
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_interview_updated_at BEFORE UPDATE ON interview
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();