# LTI System - Database Optimization & Best Practices
## Performance, Normalization, and Security Analysis

---

## 1. INDEX OPTIMIZATION ANALYSIS

### ✅ CRITICAL PERFORMANCE INDEXES IMPLEMENTED

**Primary Access Patterns:**

1. **Candidate Search by Email** ⚡
   ```sql
   CREATE INDEX idx_candidate_email ON candidate(email) WHERE is_deleted = FALSE;
   ```
   - **Query**: Login, profile lookups, duplicate detection
   - **Impact**: HIGH - Most frequent lookup operation

2. **Application Status Queries** ⚡⚡
   ```sql
   CREATE INDEX idx_application_position_status ON application(position_id, status) 
   WHERE is_deleted = FALSE;
   ```
   - **Query**: Dashboard statistics, candidate tracking
   - **Impact**: CRITICAL - Core business operation

3. **Employee Interview Schedule** ⚡
   ```sql
   CREATE INDEX idx_interview_employee_date ON interview(employee_id, interview_date) 
   WHERE is_deleted = FALSE;
   ```
   - **Query**: Interview scheduling, availability checks
   - **Impact**: HIGH - Daily operational requirement

4. **Position Discovery** ⚡
   ```sql
   CREATE INDEX idx_position_type_location ON position(employment_type, location) 
   WHERE is_deleted = FALSE;
   ```
   - **Query**: Job board search, filtering
   - **Impact**: HIGH - User-facing search performance

---

### 🔍 ADDAL INDEX RECOMMENDATIONS

**Composite Index for Complex Queries:**
```sql
-- Full application search with candidate details
CREATE INDEX idx_application_full_search ON application(candidate_id, position_id, status, application_date) 
WHERE is_deleted = FALSE;
```

**Covering Index for Dashboard Stats:**
```sql
-- Statistics query optimization (includes frequently filtered columns)
CREATE INDEX idx_position_stats_covering ON position(company_id, status, created_at) 
WHERE is_deleted = FALSE AND is_visible = TRUE;
```

---

## 2. NORMALIZATION ANALYSIS

### ✅ CURRENT NORMALIZATION LEVEL: 3NF (Third Normal Form)

**Compliance Check:**

- ✅ **1NF**: All attributes atomic (no repeating groups)
- ✅ **2NF**: No partial dependencies (proper primary keys)
- ✅ **3NF**: No transitive dependencies (proper foreign key relationships)

**Potential Improvements (4NF/BCNF):**

#### 🔄 OPPORTUNITY: Status Lookup Tables
**Current:**
```sql
status VARCHAR(50) -- Values: 'active', 'inactive', 'closed', 'on_hold'
```

**Recommended:**
```sql
CREATE TABLE position_status_lookup (
  id SERIAL PRIMARY KEY,
  code VARCHAR(20) UNIQUE NOT NULL,
  label VARCHAR(50) NOT NULL,
  description TEXT,
  sort_order INTEGER,
  is_active BOOLEAN DEFAULT TRUE
);

-- Then reference as:
CREATE TABLE position (
  -- ... other fields
  status_id INTEGER REFERENCES position_status_lookup(id)
);
```

**Benefits:**
- Centralized status management
- Easy internationalization (i18n)
- Consistent status codes across application
- Reduced storage for large tables

---

#### 🔄 OPPORTUNITY: Employment Type Normalization
**Current:**
```sql
employment_type VARCHAR(50) -- Repeated string values
```

**Recommended:**
```sql
CREATE TABLE employment_type_lookup (
  id SERIAL PRIMARY KEY,
  code VARCHAR(20) UNIQUE NOT NULL, -- 'FULL_TIME', 'PART_TIME', etc.
  label VARCHAR(50) NOT NULL,
  description TEXT
);
```

---

## 3. PERFORMANCE CONSIDERATIONS

### 🚀 POSTGRESQL-SPECIFIC OPTIMIZATIONS

**1. Partial Indexes (Already Implemented)**
```sql
-- Soft delete filtering at index level
CREATE INDEX idx_application_active ON application(candidate_id) 
WHERE is_deleted = FALSE;
```
**Benefit**: 50-70% smaller index size, faster lookups

---

**2. Expression Indexes for Advanced Search**
```sql
-- Case-insensitive name search
CREATE INDEX idx_candidate_name_lower ON candidate(
  LOWER(last_name), 
  LOWER(first_name)
) WHERE is_deleted = FALSE;
```

---

**3. JSONB Columns for Flexible Data**
```sql
ALTER TABLE position ADD COLUMN metadata JSONB;

-- Create GIN index for JSONB queries
CREATE INDEX idx_position_metadata ON position USING GIN(metadata);

-- Example flexible data:
-- {
--   "remote_work": true,
--   "visa_sponsorship": false,
--   "team_size": 15,
--   "tech_stack": ["React", "Node.js", "PostgreSQL"]
-- }
```

---

**4. Partitioning Strategy for Large Tables**
```sql
-- Partition interview table by year (for high-volume systems)
CREATE TABLE interview_2024 PARTITION OF interview
FOR VALUES FROM ('2024-01-01') TO ('2025-01-01');

CREATE TABLE interview_2025 PARTITION OF interview
FOR VALUES FROM ('2025-01-01') TO ('2026-01-01');
```

**When to Implement:**
- Interview table > 1 million rows
- Query performance degradation on date range queries
- Archive requirements for historical data

---

## 4. DATA ARCHIVAL STRATEGY

### 📦 HISTORICAL DATA MANAGEMENT

**Archival Rules:**

1. **Hired Applications** → Archive after 2 years
2. **Rejected Candidates** → Archive after 1 year  
3. **Closed Positions** → Archive after 3 years
4. **Interview Records** → Archive after 5 years

**Archival Implementation:**
```sql
-- Archive table structure
CREATE TABLE application_archive (
  LIKE application INCLUDING ALL,
  archived_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Archive function
CREATE OR REPLACE FUNCTION archive_old_applications()
RETURNS void AS $$
BEGIN
  -- Move hired applications older than 2 years
  INSERT INTO application_archive
  SELECT * FROM application
  WHERE status = 'hired' 
    AND updated_at < CURRENT_DATE - INTERVAL '2 years';
    
  -- Delete from main table
  DELETE FROM application
  WHERE status = 'hired' 
    AND updated_at < CURRENT_DATE - INTERVAL '2 years'
    AND id IN (SELECT id FROM application_archive);
END;
$$ LANGUAGE plpgsql;

-- Schedule to run monthly
```

---

## 5. SECURITY & GDPR COMPLIANCE

### 🛡️ SOFT DELETE IMPLEMENTATION

**Current Implementation:**
```sql
is_deleted BOOLEAN DEFAULT FALSE,
deleted_at TIMESTAMP WITH TIME ZONE
```

**GDPR Benefits:**
- ✅ Right to erasure (logical deletion)
- ✅ Audit trail preservation
- ✅ Data recovery capability
- ✅ Compliance reporting

---

### 🔒 ADDITIONAL SECURITY MEASURES

**1. Row-Level Security (RLS)**
```sql
ALTER TABLE candidate ENABLE ROW LEVEL SECURITY;

-- Policy: Candidates can only see their own data
CREATE POLICY candidate_isolation ON candidate
  FOR ALL
  TO application_user
  USING (id = current_setting('app.candidate_id')::INTEGER);

-- Policy: Recruiters can see all candidates
CREATE POLICY recruiter_access ON candidate
  FOR SELECT
  TO recruiter_user
  USING (true);
```

---

**2. Data Anonymization on Deletion**
```sql
CREATE OR REPLACE FUNCTION soft_delete_candidate()
RETURNS TRIGGER AS $$
BEGIN
  NEW.is_deleted := TRUE;
  NEW.deleted_at := CURRENT_TIMESTAMP;
  -- GDPR: Anonymize PII
  NEW.email := 'deleted-' || id || '@anon.example';
  NEW.phone := NULL;
  NEW.address := NULL;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER candidate_soft_delete
  BEFORE UPDATE ON candidate
  FOR EACH ROW
  WHEN (NEW.is_deleted = TRUE AND OLD.is_deleted = FALSE)
  EXECUTE FUNCTION soft_delete_candidate();
```

---

**3. Audit Trail for Critical Operations**
```sql
CREATE TABLE audit_log (
  id SERIAL PRIMARY KEY,
  table_name VARCHAR(50) NOT NULL,
  record_id INTEGER NOT NULL,
  action VARCHAR(20) NOT NULL, -- 'INSERT', 'UPDATE', 'DELETE'
  old_data JSONB,
  new_data JSONB,
  changed_by VARCHAR(100),
  changed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Generic audit trigger
CREATE OR REPLACE FUNCTION audit_trigger_func()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    INSERT INTO audit_log(table_name, record_id, action, new_data)
    VALUES(TG_TABLE_NAME, NEW.id, 'INSERT', row_to_json(NEW)::jsonb);
  ELSIF TG_OP = 'UPDATE' THEN
    INSERT INTO audit_log(table_name, record_id, action, old_data, new_data)
    VALUES(TG_TABLE_NAME, NEW.id, 'UPDATE', row_to_json(OLD)::jsonb, row_to_json(NEW)::jsonb);
  ELSIF TG_OP = 'DELETE' THEN
    INSERT INTO audit_log(table_name, record_id, action, old_data)
    VALUES(TG_TABLE_NAME, OLD.id, 'DELETE', row_to_json(OLD)::jsonb);
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Apply to sensitive tables
CREATE TRIGGER candidate_audit
  AFTER INSERT OR UPDATE OR DELETE ON candidate
  FOR EACH ROW EXECUTE FUNCTION audit_trigger_func();
```

---

## 6. QUERY PERFORMANCE MONITORING

### 📊 PERFORMANCE TRACKING QUERIES

**1. Index Usage Analysis:**
```sql
SELECT 
  schemaname,
  tablename,
  indexname,
  idx_scan as index_scans,
  idx_tup_read as tuples_read,
  idx_tup_fetch as tuples_fetched
FROM pg_stat_user_indexes
WHERE schemaname = 'public'
ORDER BY idx_scan DESC;
```

---

**2. Table Size Monitoring:**
```sql
SELECT 
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) AS size,
  pg_total_relation_size(schemaname||'.'||tablename) AS bytes
FROM pg_tables
WHERE schemaname = 'public'
ORDER BY bytes DESC;
```

---

**3. Slow Query Identification:**
```sql
-- Enable in postgresql.conf:
-- shared_preload_libraries = 'pg_stat_statements'
-- pg_stat_statements.track = all

SELECT 
  query,
  calls,
  total_time,
  mean_time,
  max_time
FROM pg_stat_statements
WHERE query NOT LIKE '%pg_stat%'
ORDER BY mean_time DESC
LIMIT 10;
```

---

## 7. CONNECTION POOLING RECOMMENDATIONS

### 🔗 POSTGRESQL CONNECTION MANAGEMENT

**Recommended Tools:**
1. **PgBouncer** - Lightweight connection pooler
2. **Prisma Connection Pooling** - Built-in pool management

**Configuration (pgbouncer.ini):**
```ini
[databases]
ltidb = host=localhost port=5432 dbname=ltidb

[pgbouncer]
pool_mode = transaction
max_client_conn = 1000
default_pool_size = 25
reserve_pool_size = 5
reserve_pool_timeout = 3
max_db_connections = 50
server_lifetime = 3600
server_idle_timeout = 600
```

---

## 8. BACKUP & DISASTER RECOVERY

### 💾 BACKUP STRATEGY

**Daily Automated Backups:**
```bash
#!/bin/bash
# Daily backup script (run via cron)

DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="/var/backups/ltidb"

# Full backup
pg_dump -U ltidbuser -h localhost -p 5432 ltidb \
  -F c -f "$BACKUP_DIR/ltidb_full_$DATE.backup"

# Compress
gzip "$BACKUP_DIR/ltidb_full_$DATE.backup"

# Keep last 30 days, delete older
find "$BACKUP_DIR" -name "*.backup.gz" -mtime +30 -delete
```

---

**Point-in-Time Recovery (PITR):**
```bash
# Enable WAL archiving in postgresql.conf
wal_level = replica
archive_mode = on
archive_command = 'cp %p /var/lib/postgresql/wal_archive/%f'
```

---

## ✅ OPTIMIZATION CHECKLIST

**Performance:**
- [x] Critical indexes implemented
- [x] Partial indexes for soft delete filtering
- [ ] Composite indexes for complex queries (recommended)
- [ ] JSONB columns for flexible metadata (optional)
- [ ] Table partitioning for large datasets (when needed)

**Normalization:**
- [x] Current schema in 3NF
- [ ] Lookup tables for status values (recommended)
- [ ] Employment type normalization (optional)

**Security:**
- [x] Soft delete for GDPR compliance
- [ ] Row-level security policies (recommended)
- [ ] Data anonymization on deletion (recommended)
- [ ] Audit trail for sensitive operations (recommended)

**Monitoring:**
- [ ] Index usage monitoring (recommended)
- [ ] Table size tracking (recommended)
- [ ] Slow query identification (recommended)
- [ ] Connection pooling configured (recommended)

**Backup:**
- [ ] Daily automated backups (recommended)
- [ ] Point-in-time recovery enabled (optional)
- [ ] Disaster recovery testing (recommended)

---

**Status: OPTIMIZATION READY** ✅  
**Priority Implementation:** Indexes, Soft Delete, Backup Strategy  
**Future Considerations:** Lookup tables, RLS policies, Audit logging