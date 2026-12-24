# Database Schema Overview (PostgreSQL)

## Core Relationships

```text
accounts_user (1) ──────< (N) complaints_complaint
accounts_user (1) ──────< (N) complaints_draft
accounts_user (1) ──────< (N) notifications_notification
accounts_user (1) ──────< (N) notifications_audit_log

departments_ward (1) ───< (N) complaints_complaint
departments_department (1) <── (N) complaints_complaint
departments_department (1) <── (N) departments_routing_rule

complaints_complaint (1) ───< (N) complaints_attachment
complaints_complaint (1) ───< (N) complaints_progress_note
complaints_complaint (1) ───< (N) complaints_field_task
complaints_complaint (1) ───< (N) complaints_feedback
complaints_complaint (1) ─── (0..1) ai_placeholders_review_suggestion
complaints_complaint (1) ─── (0..1) ai_placeholders_budget_suggestion
departments_service_provider (1) <── (N) ai_placeholders_budget_suggestion
```

## Key Design Decisions
1. **Strict Privacy Flag (`is_private`)**: Women's safety reports carry `is_private = TRUE`, indexed for fast exclusion from general queries.
2. **Auditability**: `complaints_progress_note` tracks both citizen-visible and internal staff notes, while `notifications_audit_log` logs role changes, failed sign-ins, and status transitions without sensitive credentials.
3. **Advisory AI Separation**: AI prediction and budget records live in dedicated `ai_placeholders_*` tables with explicit `human_decision` / `approval_status` fields so automated outputs never override human governance.
