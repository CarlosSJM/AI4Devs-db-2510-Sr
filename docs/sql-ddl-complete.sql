-- =====================================================
-- LTI SYSTEM - COMPLETE DATABASE SCHEMA
-- PostgreSQL DDL with Normalization & Best Practices
-- =====================================================

-- Drop existing tables (for clean recreation - careful in production!)
DROP TABLE IF EXISTS interview CASCADE;
DROP TABLE IF EXISTS application CASCADE;
DROP TABLE IF EXISTS interview_step CASCADE;
DROP TABLE IF EXISTS interview_type CASCADE;
DROP TABLE IF EXISTS interview_flow CASCADE;
DROP TABLE IF EXISTS position CASCADE;
DROP TABLE IF EXISTS employee CASCADE;
DROP TABLE IF EXISTS company CASCADE;
DROP TABLE IF EXISTS resume CASCADE;
DROP TABLE IF EXISTS work_experience CASCADE;
DROP TABLE IF EXISTS education CASCADE;
DROP TABLE IF EXISTS candidate CASCADE;

-- =====================================================
-- EXISTING TABLES (UPDATED with timestamps & soft delete)
-- =====================================================

CREATE TABLE candidate (
    id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(15),
    address VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT candidate_email_not_deleted CHECK (is_deleted = FALSE OR email IS NULL)
);

CREATE TABLE education (
    id SERIAL PRIMARY KEY,
    institution VARCHAR(100) NOT NULL,
    title VARCHAR(250) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    candidate_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT education_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT education_candidate_fk FOREIGN KEY (candidate_id) 
        REFERENCES candidate(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE work_experience (
    id SERIAL PRIMARY KEY,
    company VARCHAR(100) NOT NULL,
    position VARCHAR(100) NOT NULL,
    description VARCHAR(200),
    start_date DATE NOT NULL,
    end_date DATE,
    candidate_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT work_experience_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT work_experience_candidate_fk FOREIGN KEY (candidate_id) 
        REFERENCES candidate(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE resume (
    id SERIAL PRIMARY KEY,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    upload_date DATE NOT NULL,
    candidate_id INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    CONSTRAINT resume_candidate_fk FOREIGN KEY (candidate_id) 
        REFERENCES candidate(id) ON DELETE RESTRICT ON UPDATE CASCADE
);

-- =====================================================
-- NEW TABLES - LTI RECRUITMENT SYSTEM
-- =====================================================

-- COMPANY: Companies offering positions
CREATE TABLE company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- EMPLOYEE: Company employees who conduct interviews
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
        REFERENCES company(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT employee_email_unique UNIQUE (email, is_deleted)
);

-- INTERVIEW_TYPE: Types of interviews (technical, HR, behavioral, etc.)
CREATE TABLE interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- INTERVIEW_FLOW: Templates for interview processes
CREATE TABLE interview_flow (
    id SERIAL PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP WITH TIME ZONE
);

-- INTERVIEW_STEP: Steps within an interview flow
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
        REFERENCES interview_type(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT interview_step_order_unique UNIQUE (interview_flow_id, order_index, is_deleted)
);

-- POSITION: Job positions offered by companies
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
    CONSTRAINT position_salary_check CHECK (salary_max IS NULL OR salary_min IS NULL OR salary_max >= salary_min),
    CONSTRAINT position_status_check CHECK (status IN ('active', 'inactive', 'closed', 'on_hold')),
    CONSTRAINT position_employment_type_check CHECK (employment_type IN ('full-time', 'part-time', 'contract', 'internship', 'temporary') OR employment_type IS NULL)
);

-- APPLICATION: Candidates applying for positions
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
    CONSTRAINT application_unique UNIQUE (position_id, candidate_id, is_deleted),
    CONSTRAINT application_status_check CHECK (status IN ('applied', 'under_review', 'interviewing', 'rejected', 'offered', 'hired', 'withdrawn'))
);

-- INTERVIEW: Specific interview instances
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
        REFERENCES employee(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT interview_score_check CHECK (score IS NULL OR (score >= 0 AND score <= 100)),
    CONSTRAINT interview_result_check CHECK (result IN ('pending', 'passed', 'failed', 'cancelled', 'rescheduled') OR result IS NULL)
);

-- =====================================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- =====================================================

-- Candidate indexes
CREATE INDEX idx_candidate_email ON candidate(email) WHERE is_deleted = FALSE;
CREATE INDEX idx_candidate_name ON candidate(last_name, first_name) WHERE is_deleted = FALSE;

-- Application indexes (critical for performance)
CREATE INDEX idx_application_position_status ON application(position_id, status) WHERE is_deleted = FALSE;
CREATE INDEX idx_application_candidate ON application(candidate_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_application_date ON application(application_date) WHERE is_deleted = FALSE;

-- Position indexes
CREATE INDEX idx_position_company_status ON position(company_id, status) WHERE is_deleted = FALSE;
CREATE INDEX idx_position_type_location ON position(employment_type, location) WHERE is_deleted = FALSE;
CREATE INDEX idx_position_deadline ON position(application_deadline) WHERE is_deleted = FALSE AND application_deadline >= CURRENT_DATE;

-- Interview indexes
CREATE INDEX idx_interview_employee_date ON interview(employee_id, interview_date) WHERE is_deleted = FALSE;
CREATE INDEX idx_interview_application ON interview(application_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_interview_result ON interview(result) WHERE is_deleted = FALSE;

-- Employee indexes
CREATE INDEX idx_employee_company_active ON employee(company_id, is_active) WHERE is_deleted = FALSE;
CREATE INDEX idx_employee_email ON employee(email) WHERE is_deleted = FALSE;

-- Work experience and education indexes
CREATE INDEX idx_education_candidate ON education(candidate_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_work_experience_candidate ON work_experience(candidate_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_resume_candidate ON resume(candidate_id) WHERE is_deleted = FALSE;

-- =====================================================
-- FUNCTIONS FOR AUTOMATIC UPDATED_AT
-- =====================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Create triggers for all tables with updated_at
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

-- =====================================================
-- VIEWS FOR COMMON QUERIES
-- =====================================================

-- Active positions with company info
CREATE VIEW active_positions_view AS
SELECT 
    p.id,
    p.title,
    p.location,
    p.employment_type,
    p.salary_min,
    p.salary_max,
    p.application_deadline,
    c.name as company_name,
    p.status
FROM position p
JOIN company c ON p.company_id = c.id
WHERE p.is_deleted = FALSE 
  AND c.is_deleted = FALSE
  AND p.is_visible = TRUE
  AND p.status = 'active';

-- Candidate applications summary
CREATE VIEW candidate_applications_view AS
SELECT 
    c.id as candidate_id,
    c.first_name,
    c.last_name,
    c.email,
    COUNT(a.id) as total_applications,
    COUNT(CASE WHEN a.status = 'interviewing' THEN 1 END) as active_interviews,
    MAX(a.application_date) as last_application_date
FROM candidate c
LEFT JOIN application a ON c.id = a.candidate_id AND a.is_deleted = FALSE
WHERE c.is_deleted = FALSE
GROUP BY c.id, c.first_name, c.last_name, c.email;

-- Pending interviews view
CREATE VIEW pending_interviews_view AS
SELECT 
    i.id,
    i.interview_date,
    ist.name as step_name,
    e.name as employee_name,
    c.first_name,
    c.last_name,
    p.title as position_title,
    i.status,
    i.result
FROM interview i
JOIN application a ON i.application_id = a.id
JOIN candidate c ON a.candidate_id = c.id
JOIN position p ON a.position_id = p.id
JOIN interview_step ist ON i.interview_step_id = ist.id
JOIN employee e ON i.employee_id = e.id
WHERE i.is_deleted = FALSE
  AND i.result IN ('pending', 'rescheduled')
  AND i.interview_date >= CURRENT_DATE
ORDER BY i.interview_date ASC;