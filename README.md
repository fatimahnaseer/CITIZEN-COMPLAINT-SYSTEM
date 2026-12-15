# Citizen Complaint System (FYP)

An integrated civic complaint management platform designed for Punjab citizens, housing societies, municipal departments, and field teams. Built as a structured, modular **Final Year Project (FYP)** ready for collaborative development by a 4-member team using GitHub branches, pull requests, and Jira sprints.

> **Important Prototype Boundaries**
> - **No live NADRA or government API connections:** CNIC, OTP (`123456` demo code), departments, wards, and service providers use simulated/test data.
> - **AI modules are Sprint-2/3 placeholders:** Classification, severity, duplicate detection, budget estimation, and bilingual chatbot currently return clearly labeled mock/advisory outputs requiring human review.
> - **Not an emergency service:** Sensitive **Women's Safety** reports are flagged `is_private=True`, isolated from public dashboards/heatmaps/AI chatbot responses, and restricted to the submitting citizen and authorized `safety_officer` / `admin` personnel.

---

## Project Structure

```text
punjab_citizen_complaint_system/
â”œâ”€â”€ mobile_app/      # Flutter & Dart citizen app (all 22 Figma screens + reusable widgets)
â”œâ”€â”€ admin_web/       # HTML, CSS, JavaScript & Bootstrap 5 admin portal (all 16 Figma screens)
â”œâ”€â”€ backend/         # Python Django & Django REST Framework API + role-based permissions
â”œâ”€â”€ database/        # PostgreSQL DDL schema (schema.sql), seed data & ER documentation
â”œâ”€â”€ docs/            # Architecture, Jira & Git workflow for 4 devs, API docs, Figma mapping
â”œâ”€â”€ .env.example     # Sample environment variables
â”œâ”€â”€ .gitignore       # Shared Git ignore rules
â””â”€â”€ README.md        # You are here
```

---

## Technology Stack

| Layer | Technologies |
| :--- | :--- |
| **Citizen Mobile App** | Flutter, Dart, Material 3, `http` REST client, `provider`-style `ChangeNotifier` state |
| **Admin Web Portal** | HTML5, CSS3, Bootstrap 5.3, Bootstrap Icons, Vanilla ES6+ JavaScript |
| **Backend API** | Python 3.11+, Django 5+, Django REST Framework, Token Authentication, `django-cors-headers` |
| **Database** | PostgreSQL 15+ (with SQLite fallback option for rapid local testing) |
| **Communication** | JSON over REST APIs |

---

## Quick Start Guide

### 1. Database Setup (PostgreSQL)
1. Install PostgreSQL and create a database:
   ```sql
   CREATE DATABASE punjab_complaints_db;
   CREATE USER punjab_admin WITH PASSWORD 'change_me_postgres_password';
   GRANT ALL PRIVILEGES ON DATABASE punjab_complaints_db TO punjab_admin;
   ```
2. Optionally inspect or apply [`database/schema.sql`](database/schema.sql) and [`database/seed_data.sql`](database/seed_data.sql), or let Django migrations create the tables directly (recommended when running Django).
   See [`database/README.md`](database/README.md) for details.

### 2. Backend Setup (Django + DRF)
```bash
cd backend
python -m venv .venv
# Windows: .venv\Scripts\activate  |  macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp ../.env.example .env   # Adjust DB_ENGINE=postgresql or sqlite
python manage.py makemigrations
python manage.py migrate
python manage.py seed_demo_data
python manage.py runserver
```
- API root / health check: `http://127.0.0.1:8000/api/health/`
- Django Admin: `http://127.0.0.1:8000/admin/`
- Run tests: `python manage.py test`

### 3. Admin Web Portal (HTML / Bootstrap / JS)
1. Open [`admin_web/01-operations-overview.html`](admin_web/01-operations-overview.html) directly in a browser **or** serve the folder locally:
   ```bash
   cd admin_web
   python -m http.server 5500
   ```
2. Visit `http://127.0.0.1:5500/01-operations-overview.html`.
3. By default, the portal works with **built-in realistic sample data** if the backend is offline, and automatically connects to `http://127.0.0.1:8000/api/` when Django is running (configurable in `admin_web/assets/js/config.js`).

### 4. Citizen Mobile App (Flutter)
```bash
cd mobile_app
flutter pub get
flutter run
```
- Update `ApiConstants.baseUrl` in `mobile_app/lib/core/constants/app_constants.dart` (`http://10.0.2.2:8000/api` for Android Emulator, `http://127.0.0.1:8000/api` for iOS/Desktop/Web).
- Demo credentials & test OTP (`123456`) are documented in [`docs/API_ENDPOINTS.md`](docs/API_ENDPOINTS.md).

---

## Team Division (4 Developers + Jira + GitHub)

See [`docs/JIRA_AND_GIT_WORKFLOW.md`](docs/JIRA_AND_GIT_WORKFLOW.md) for the complete 4-developer Jira board, branch naming (`feature/ccs-101-...`), and Pull Request checklist:
- **Developer 1 (Mobile Auth & Onboarding):** Flutter welcome, registration 3-step wizard, test CNIC/OTP, privacy consent, profile, forgot password.
- **Developer 2 (Mobile Complaints & Citizen Services):** Flutter home, categories, 4-step complaint wizard, drafts, tracking, notifications, private women's safety, AI assistant placeholder.
- **Developer 3 (Admin Web Portal):** All 16 Bootstrap admin screens, reusable layout/sidebar/topbar, client-side validation, filtering, CSV export, API integration.
- **Developer 4 (Backend & PostgreSQL):** Django apps (`accounts`, `complaints`, `departments`, `notifications`, `ai_placeholders`), RBAC & privacy rules, PostgreSQL schema, seed commands, unit tests.
