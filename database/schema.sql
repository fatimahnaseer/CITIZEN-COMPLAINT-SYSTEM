-- =============================================================================
-- Citizen Complaint System â€” PostgreSQL Schema Reference (DDL)
-- =============================================================================
-- Target RDBMS: PostgreSQL 15+
-- Notes:
--   * No live NADRA or government database connections.
--   * Sensitive women's safety complaints use is_private = TRUE and strict RBAC.
--   * Passwords are stored exclusively as salted hashes; OTPs are never logged.
-- =============================================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- -----------------------------------------------------------------------------
-- 1. Accounts & Role-Based Access Control
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS accounts_user (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(128) NOT NULL,
    full_name VARCHAR(160) NOT NULL DEFAULT '',
    email VARCHAR(254) NOT NULL UNIQUE,
    phone_number VARCHAR(20) NOT NULL DEFAULT '',
    role VARCHAR(20) NOT NULL DEFAULT 'citizen'
        CHECK (role IN ('citizen', 'field_worker', 'dept_staff', 'safety_officer', 'admin')),
    -- TEST DATA ONLY: Masked or synthetic CNIC for prototype academic validation
    cnic_test_masked VARCHAR(20) NOT NULL DEFAULT '',
    district VARCHAR(80) NOT NULL DEFAULT 'Lahore',
    tehsil VARCHAR(80) NOT NULL DEFAULT '',
    preferred_language VARCHAR(5) NOT NULL DEFAULT 'en' CHECK (preferred_language IN ('en', 'ur')),
    phone_verified BOOLEAN NOT NULL DEFAULT FALSE,
    privacy_consent_accepted BOOLEAN NOT NULL DEFAULT FALSE,
    gps_consent_accepted BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_staff BOOLEAN NOT NULL DEFAULT FALSE,
    is_superuser BOOLEAN NOT NULL DEFAULT FALSE,
    date_joined TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_login TIMESTAMPTZ NULL
);

CREATE INDEX IF NOT EXISTS idx_accounts_user_role ON accounts_user(role);
CREATE INDEX IF NOT EXISTS idx_accounts_user_phone ON accounts_user(phone_number);

-- -----------------------------------------------------------------------------
-- 2. Wards, Simulated Departments, Housing Societies & Routing Rules
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS departments_ward (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(32) NOT NULL UNIQUE,
    name VARCHAR(120) NOT NULL,
    city VARCHAR(80) NOT NULL DEFAULT 'Lahore',
    district VARCHAR(80) NOT NULL DEFAULT 'Lahore',
    area_type VARCHAR(30) NOT NULL DEFAULT 'municipal_ward'
        CHECK (area_type IN ('municipal_ward', 'housing_society', 'tehsil_zone')),
    center_lat NUMERIC(10, 7) NULL,
    center_lng NUMERIC(10, 7) NULL,
    is_simulated BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS departments_department (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(160) NOT NULL UNIQUE,
    organization_type VARCHAR(30) NOT NULL DEFAULT 'government_department'
        CHECK (organization_type IN ('government_department', 'housing_society')),
    coverage_area VARCHAR(180) NOT NULL DEFAULT '',
    contact_email VARCHAR(254) NOT NULL DEFAULT '',
    is_simulated BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS departments_routing_rule (
    id BIGSERIAL PRIMARY KEY,
    category VARCHAR(32) NOT NULL,
    ward_id BIGINT NULL REFERENCES departments_ward(id) ON DELETE SET NULL,
    department_id BIGINT NOT NULL REFERENCES departments_department(id) ON DELETE CASCADE,
    default_team_name VARCHAR(120) NOT NULL DEFAULT 'Maintenance Team A',
    priority_weight INTEGER NOT NULL DEFAULT 1,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- -----------------------------------------------------------------------------
-- 3. Simulated Service Providers & Repair Cost Reference Dataset
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS departments_service_provider (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(160) NOT NULL,
    service_category VARCHAR(100) NOT NULL,
    coverage_area VARCHAR(180) NOT NULL DEFAULT '',
    contact_phone VARCHAR(30) NOT NULL DEFAULT '',
    rating NUMERIC(3, 2) NOT NULL DEFAULT 4.20,
    is_sample_data BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS departments_repair_cost_reference (
    id BIGSERIAL PRIMARY KEY,
    category VARCHAR(32) NOT NULL,
    severity VARCHAR(20) NOT NULL CHECK (severity IN ('low', 'medium', 'high')),
    unit_description VARCHAR(120) NOT NULL,
    min_cost_pkr INTEGER NOT NULL CHECK (min_cost_pkr >= 0),
    max_cost_pkr INTEGER NOT NULL CHECK (max_cost_pkr >= min_cost_pkr),
    source_label VARCHAR(160) NOT NULL DEFAULT 'Sample municipal estimate',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 4. Complaints, Drafts, Progress Notes, Field Tasks & Feedback
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS complaints_complaint (
    id BIGSERIAL PRIMARY KEY,
    reference VARCHAR(32) NOT NULL UNIQUE,
    citizen_id BIGINT NOT NULL REFERENCES accounts_user(id) ON DELETE PROTECT,
    category VARCHAR(32) NOT NULL CHECK (
        category IN ('pothole', 'garbage', 'sewage', 'water', 'streetlight', 'electricity', 'gas', 'womens_safety', 'parking')
    ),
    title VARCHAR(180) NOT NULL,
    description TEXT NOT NULL,
    address VARCHAR(300) NOT NULL DEFAULT '',
    latitude NUMERIC(10, 7) NULL,
    longitude NUMERIC(10, 7) NULL,
    ward_id BIGINT NULL REFERENCES departments_ward(id) ON DELETE SET NULL,
    department_id BIGINT NULL REFERENCES departments_department(id) ON DELETE SET NULL,
    assigned_team VARCHAR(120) NOT NULL DEFAULT '',
    status VARCHAR(20) NOT NULL DEFAULT 'submitted'
        CHECK (status IN ('submitted', 'review', 'assigned', 'progress', 'resolved', 'reopened')),
    priority VARCHAR(20) NOT NULL DEFAULT 'medium'
        CHECK (priority IN ('low', 'medium', 'high', 'urgent')),
    is_private BOOLEAN NOT NULL DEFAULT FALSE,
    false_report_acknowledged BOOLEAN NOT NULL DEFAULT FALSE,
    noticed_at TIMESTAMPTZ NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_complaints_status ON complaints_complaint(status);
CREATE INDEX IF NOT EXISTS idx_complaints_category ON complaints_complaint(category);
CREATE INDEX IF NOT EXISTS idx_complaints_private ON complaints_complaint(is_private);
CREATE INDEX IF NOT EXISTS idx_complaints_citizen ON complaints_complaint(citizen_id);

CREATE TABLE IF NOT EXISTS complaints_attachment (
    id BIGSERIAL PRIMARY KEY,
    complaint_id BIGINT NOT NULL REFERENCES complaints_complaint(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_url VARCHAR(500) NOT NULL DEFAULT '',
    mime_type VARCHAR(50) NOT NULL DEFAULT 'image/jpeg',
    size_bytes INTEGER NOT NULL DEFAULT 0,
    is_after_work_photo BOOLEAN NOT NULL DEFAULT FALSE,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS complaints_draft (
    id BIGSERIAL PRIMARY KEY,
    citizen_id BIGINT NOT NULL REFERENCES accounts_user(id) ON DELETE CASCADE,
    category VARCHAR(32) NOT NULL DEFAULT 'pothole',
    title VARCHAR(180) NOT NULL DEFAULT '',
    description TEXT NOT NULL DEFAULT '',
    address VARCHAR(300) NOT NULL DEFAULT '',
    latitude NUMERIC(10, 7) NULL,
    longitude NUMERIC(10, 7) NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS complaints_progress_note (
    id BIGSERIAL PRIMARY KEY,
    complaint_id BIGINT NOT NULL REFERENCES complaints_complaint(id) ON DELETE CASCADE,
    author_id BIGINT NOT NULL REFERENCES accounts_user(id) ON DELETE PROTECT,
    note TEXT NOT NULL,
    status_snapshot VARCHAR(20) NOT NULL DEFAULT '',
    is_internal BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS complaints_field_task (
    id BIGSERIAL PRIMARY KEY,
    complaint_id BIGINT NOT NULL REFERENCES complaints_complaint(id) ON DELETE CASCADE,
    assigned_worker_id BIGINT NULL REFERENCES accounts_user(id) ON DELETE SET NULL,
    task_title VARCHAR(180) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'in_progress', 'completed')),
    worker_notes TEXT NOT NULL DEFAULT '',
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS complaints_feedback (
    id BIGSERIAL PRIMARY KEY,
    complaint_id BIGINT NOT NULL REFERENCES complaints_complaint(id) ON DELETE CASCADE,
    citizen_id BIGINT NOT NULL REFERENCES accounts_user(id) ON DELETE PROTECT,
    is_resolved_confirmed BOOLEAN NOT NULL DEFAULT TRUE,
    rating INTEGER NOT NULL DEFAULT 5 CHECK (rating BETWEEN 1 AND 5),
    comments TEXT NOT NULL DEFAULT '',
    reopen_requested BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 5. Notifications & Security Audit Logs
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS notifications_notification (
    id BIGSERIAL PRIMARY KEY,
    recipient_id BIGINT NOT NULL REFERENCES accounts_user(id) ON DELETE CASCADE,
    complaint_id BIGINT NULL REFERENCES complaints_complaint(id) ON DELETE SET NULL,
    title VARCHAR(160) NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS notifications_audit_log (
    id BIGSERIAL PRIMARY KEY,
    actor_id BIGINT NULL REFERENCES accounts_user(id) ON DELETE SET NULL,
    action VARCHAR(80) NOT NULL,
    target_type VARCHAR(60) NOT NULL,
    target_id VARCHAR(64) NOT NULL DEFAULT '',
    detail TEXT NOT NULL DEFAULT '',
    ip_address VARCHAR(45) NOT NULL DEFAULT '',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -----------------------------------------------------------------------------
-- 6. AI Placeholder Records (Advisory Only â€” Sprint 2/3 Integration Stubs)
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS ai_placeholders_review_suggestion (
    id BIGSERIAL PRIMARY KEY,
    complaint_id BIGINT NOT NULL UNIQUE REFERENCES complaints_complaint(id) ON DELETE CASCADE,
    predicted_category VARCHAR(32) NOT NULL,
    confidence_label VARCHAR(20) NOT NULL DEFAULT '0.84 (Mock)',
    severity_estimate VARCHAR(20) NOT NULL DEFAULT 'medium',
    priority_suggestion VARCHAR(20) NOT NULL DEFAULT 'high',
    contributing_factors TEXT NOT NULL DEFAULT '',
    possible_duplicate_ref VARCHAR(32) NOT NULL DEFAULT '',
    human_decision VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (human_decision IN ('pending', 'confirmed', 'overridden')),
    reviewed_by_id BIGINT NULL REFERENCES accounts_user(id) ON DELETE SET NULL,
    reviewed_at TIMESTAMPTZ NULL
);

CREATE TABLE IF NOT EXISTS ai_placeholders_budget_suggestion (
    id BIGSERIAL PRIMARY KEY,
    complaint_id BIGINT NOT NULL UNIQUE REFERENCES complaints_complaint(id) ON DELETE CASCADE,
    estimated_min_pkr INTEGER NOT NULL DEFAULT 0,
    estimated_max_pkr INTEGER NOT NULL DEFAULT 0,
    estimate_factors TEXT NOT NULL DEFAULT '',
    suggested_provider_id BIGINT NULL REFERENCES departments_service_provider(id) ON DELETE SET NULL,
    approval_status VARCHAR(20) NOT NULL DEFAULT 'pending'
        CHECK (approval_status IN ('pending', 'approved', 'rejected')),
    approved_by_id BIGINT NULL REFERENCES accounts_user(id) ON DELETE SET NULL,
    approved_at TIMESTAMPTZ NULL
);

CREATE TABLE IF NOT EXISTS ai_placeholders_kb_faq (
    id BIGSERIAL PRIMARY KEY,
    language VARCHAR(5) NOT NULL DEFAULT 'en' CHECK (language IN ('en', 'ur')),
    question VARCHAR(255) NOT NULL,
    answer TEXT NOT NULL,
    topic VARCHAR(60) NOT NULL DEFAULT 'general',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
