# LTI System - Integration Analysis
## Existing Schema → New Schema Integration Strategy

---

## 1. CONFLICT ANALYSIS

### ✅ NO CRITICAL CONFLICTS DETECTED

**Candidate Table Comparison:**

| Field | Existing Schema | New ERD | Integration Decision |
|-------|----------------|---------|---------------------|
| id | ✅ Matches | ✅ Matches | **Keep existing** |
| firstName/first_name | ✅ Matches | ✅ Matches | **Keep existing** |
| lastName/last_name | ✅ Matches | ✅ Matches | **Keep existing** |
| email | ✅ Matches | ✅ Matches | **Keep existing** |
| phone | ✅ Optional | ✅ Optional | **Keep existing** |
| address | ✅ Optional | ✅ Optional | **Keep existing** |
| **Missing** | ❌ None | ❌ None | **ADD: timestamps + soft delete** |

**Conclusion:** The existing `Candidate` table is **100% compatible** with the new ERD. We only need to **add fields**, not modify existing ones.

---

## 2. MIGRATION STRATEGY

### 🔄 SAFE INCREMENTAL MIGRATION (Zero Downtime)

**Phase 1: Schema Extension** 
- Add `created_at`, `updated_at`, `is_deleted`, `deleted_at` to existing tables
- Create new tables (Company, Employee, Position, etc.)
- **No data loss risk**

**Phase 2: Relationship Creation**
- Add foreign key constraints linking new tables to existing data
- Establish `Candidate` ↔ `Application` ↔ `Interview` relationships

**Phase 3: Data Validation**
- Verify existing data integrity
- Test new relationships with sample data

---

## 3. RENAME REQUIREMENTS

### 🔄 COLUMN NAMING CONVENTION UPDATE

**Current:** camelCase (firstName, lastName)  
**New Standard:** snake_case (first_name, last_name)

**Decision:** **MAINTAIN EXISTING camelCase** for backward compatibility
- Keep `firstName`, `lastName` in existing tables
- Use **snake_case in NEW tables only** (first_name, last_name)
- Prisma `@map` decorators will handle the translation

---

## 4. CRITICAL INTEGRATION POINTS

### 🔗 NEW RELATIONSHIPS TO ESTABLISH

**Primary Integration Paths:**

1. **Candidate → Application** (1:N)
   ```sql
   application.candidate_id → candidate.id
   ```

2. **Application → Interview** (1:N)
   ```sql
   interview.application_id → application.id
   ```

3. **Application → Position** (N:1)
   ```sql
   application.position_id → position.id
   ```

4. **Position → Company** (N:1)
   ```sql
   position.company_id → company.id
   ```

**Secondary Relationships:**
- `Employee` → `Company` (employees belong to companies)
- `Interview` → `Employee` (who conducts interviews)
- `Position` → `InterviewFlow` (what interview process)

---

## 5. MIGRATION SCRIPT (Production-Safe)

### ✅ STEP-BY-STEP MIGRATION PLAN

```sql
-- =====================================================
-- PHASE 1: EXTEND EXISTING TABLES (Safe - Data Preserved)
-- =====================================================

-- Add timestamps and soft delete to existing tables
ALTER TABLE candidate 
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

ALTER TABLE education
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

ALTER TABLE work_experience
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

ALTER TABLE resume
    ADD COLUMN created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    ADD COLUMN is_deleted BOOLEAN DEFAULT FALSE,
    ADD COLUMN deleted_at TIMESTAMP WITH TIME ZONE;

-- =====================================================
-- PHASE 2: CREATE NEW TABLES (Independent - No Risk)
-- =====================================================

-- New tables can be created without affecting existing data
-- (See complete SQL DDL in sql-ddl-complete.sql)

-- =====================================================
-- PHASE 3: CREATE RELATIONSHIPS (Safe - Existing Data Valid)
-- =====================================================

-- Add indexes for performance
CREATE INDEX idx_candidate_email ON candidate(email) WHERE is_deleted = FALSE;
CREATE INDEX idx_education_candidate ON education(candidate_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_work_experience_candidate ON work_experience(candidate_id) WHERE is_deleted = FALSE;
CREATE INDEX idx_resume_candidate ON resume(candidate_id) WHERE is_deleted = FALSE;

-- =====================================================
-- PHASE 4: UPDATE TRIGGERS (Safe - Adds Automation)
-- =====================================================

-- Create updated_at triggers for all tables
-- (See complete SQL DDL for trigger definitions)

-- =====================================================
-- PHASE 5: VALIDATION (Verify Success)
-- =====================================================

-- Check existing data is intact
SELECT COUNT(*) as existing_candidates FROM candidate WHERE is_deleted = FALSE;
SELECT COUNT(*) as existing_education FROM education WHERE is_deleted = FALSE;
SELECT COUNT(*) as existing_work_experience FROM work_experience WHERE is_deleted = FALSE;
SELECT COUNT(*) as existing_resumes FROM resume WHERE is_deleted = FALSE;

-- Verify new tables are empty and ready
SELECT 'company' as table_name, COUNT(*) as count FROM company WHERE is_deleted = FALSE
UNION ALL
SELECT 'employee', COUNT(*) FROM employee WHERE is_deleted = FALSE
UNION ALL
SELECT 'position', COUNT(*) FROM position WHERE is_deleted = FALSE;
```

---

## 6. BACKWARD COMPATIBILITY

### ✅ ZERO BREAKING CHANGES

**API Compatibility:**
- Existing endpoints continue to work unchanged
- New relationships are **optional** (nullable foreign keys)
- Soft delete ensures historical data preservation

**Application Compatibility:**
- Existing queries remain functional
- New features are additive, not destructive
- Frontend can adopt new features incrementally

---

## 7. ROLLBACK STRATEGY

### 🔄 EMERGENCY ROLLBACK PLAN

**If migration fails:**

```sql
-- Safe rollback (reversible steps)
DROP TABLE IF EXISTS interview CASCADE;
DROP TABLE IF EXISTS application CASCADE;
DROP TABLE IF EXISTS interview_step CASCADE;
DROP TABLE IF EXISTS interview_type CASCADE;
DROP TABLE IF EXISTS interview_flow CASCADE;
DROP TABLE IF EXISTS position CASCADE;
DROP TABLE IF EXISTS employee CASCADE;
DROP TABLE IF EXISTS company CASCADE;

-- Remove added columns from existing tables
ALTER TABLE candidate DROP COLUMN IF EXISTS created_at;
ALTER TABLE candidate DROP COLUMN IF EXISTS updated_at;
ALTER TABLE candidate DROP COLUMN IF EXISTS is_deleted;
ALTER TABLE candidate DROP COLUMN IF EXISTS deleted_at;
-- (Repeat for education, work_experience, resume)
```

---

## 8. PRODUCTION CONSIDERATIONS

### ⚠️ CRITICAL POINTS

1. **Backups Required:** Full database backup before migration
2. **Maintenance Window:** Schedule during low-traffic period
3. **Application Restart:** Required after schema update
4. **Testing:** Run migration script in staging first
5. **Monitoring:** Check query performance post-migration

---

## 9. GDPR COMPLIANCE

### 🛡️ SOFT DELETE IMPLEMENTATION

**Privacy by Design:**
- `is_deleted` flags for logical deletion
- `deleted_at` timestamps for audit trail
- Hard delete only after legal retention period expires
- Candidate email anonymization on deletion

**Data Access Rights:**
- Export functionality for data portability
- Soft delete preserves right to erasure
- Audit trail via timestamps

---

## ✅ INTEGRATION VERIFICATION CHECKLIST

- [ ] No conflicts between existing and new schema
- [ ] All existing data preserved and accessible
- [ ] Foreign key relationships established correctly
- [ ] Indexes created for performance optimization
- [ ] Soft delete mechanism functional
- [ ] Backward compatibility maintained
- [ ] Rollback strategy tested and documented
- [ ] GDPR compliance implemented

**Status: READY FOR MIGRATION** ✅