-- =====================================================
-- LTI SYSTEM MIGRATION - PRESERVE EXISTING DATA
-- Date: 2025-01-08
-- Description: Add recruitment system while preserving existing data
-- =====================================================

-- =====================================================
-- PHASE 1: EXTEND EXISTING TABLES (Safe - Data Preserved)
-- =====================================================

-- Add timestamps and soft delete to candidate table
ALTER TABLE candidate 
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- Add timestamps and soft delete to education table
ALTER TABLE education
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- Add timestamps and soft delete to work_experience table
ALTER TABLE work_experience
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- Add timestamps and soft delete to resume table
ALTER TABLE resume
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- =====================================================
-- PHASE 2: CREATE NEW TABLES (Independent - No Risk)
-- =====================================================

-- Company table
CREATE TABLE company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Employee table
CREATE TABLE employee (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL,
    role VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT employee_company_fk FOREIGN KEY (company_id) 
        REFERENCES company(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Interview_type table
CREATE TABLE interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Interview_flow table
CREATE TABLE interview_flow (
    id SERIAL PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- Interview_step table
CREATE TABLE interview_step (
    id SERIAL PRIMARY KEY,
    interview_flow_id INTEGER NOT NULL,
    interview_type_id INTEGER NOT NULL,
    name VARCHAR(255) NOT NULL,
    order_index INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT interview_step_flow_fk FOREIGN KEY (interview_flow_id) 
        REFERENCES interview_flow(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT interview_step_type_fk FOREIGN KEY (interview_type_id) 
        REFERENCES interview_type(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Position table
CREATE TABLE position (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    interview_flow_id INTEGER,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    status VARCHAR(50) DEFAULT 'active',
    is_visible BOOLEAN DEFAULT TRUE,
    location VARCHAR(255),
    job_description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min NUMERIC(12,2),
    salary_max NUMERIC(12,2),
    employment_type VARCHAR(50),
    benefits TEXT,
    company_description TEXT,
    application_deadline DATE,
    contact_info VARCHAR(255),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT position_company_fk FOREIGN KEY (company_id) 
        REFERENCES company(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT position_flow_fk FOREIGN KEY (interview_flow_id) 
        REFERENCES interview_flow(id) ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT position_salary_check CHECK (salary_max IS NULL OR salary_min IS NULL OR salary_max >= salary_min)
);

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
        REFERENCES candidate(id) ON DELETE RESTRICT ON UPDATE CASCADE,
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
CREATE INDEX idx_candidate_email ON candidate(email);
CREATE INDEX idx_education_candidate ON education(candidate_id);
CREATE INDEX idx_work_experience_candidate ON work_experience(candidate_id);
CREATE INDEX idx_resume_candidate ON resume(candidate_id);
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
CREATE TRIGGER update_candidate_updated_at BEFORE UPDATE ON candidate
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_education_updated_at BEFORE UPDATE ON education
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_work_experience_updated_at BEFORE UPDATE ON work_experience
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_resume_updated_at BEFORE UPDATE ON resume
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