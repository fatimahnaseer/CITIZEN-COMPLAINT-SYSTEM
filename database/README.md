# PostgreSQL Database Layer (`database/`)

This directory contains the standalone PostgreSQL DDL schema, sample seed data, and relationship documentation for the **Citizen Complaint System**.

> **Note for Developers:** When running Django locally or in staging, Django's `manage.py migrate` manages the live tables automatically using the models in `backend/apps/*/models.py`. These SQL files serve as:
> 1. Reference DDL for PostgreSQL setup, DBAs, and FYP documentation/ER diagrams.
> 2. Standalone seed scripts (`seed_data.sql`) for testing PostgreSQL queries directly.

---

## Files
- [`schema.sql`](schema.sql) â€” Complete PostgreSQL 15+ tables, foreign keys, check constraints, and indexes.
- [`seed_data.sql`](seed_data.sql) â€” Sample Punjab wards, simulated departments, service providers, repair cost references, and bilingual FAQs.
- [`SCHEMA_OVERVIEW.md`](SCHEMA_OVERVIEW.md) â€” Entity-relationship summary and privacy/indexing notes.

---

## Setup Commands (PostgreSQL)

```bash
psql -U postgres -c "CREATE DATABASE punjab_complaints_db;"
psql -U postgres -c "CREATE USER punjab_admin WITH PASSWORD 'change_me_postgres_password';"
psql -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE punjab_complaints_db TO punjab_admin;"

# Optional standalone SQL execution (if not using Django migrations):
psql -U punjab_admin -d punjab_complaints_db -f schema.sql
psql -U punjab_admin -d punjab_complaints_db -f seed_data.sql
```
