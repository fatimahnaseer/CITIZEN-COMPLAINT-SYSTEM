# Jira Task Breakdown & GitHub Workflow (4 Beginner Developers)

This guide helps a 4-student FYP team divide work cleanly across GitHub branches and Pull Requests without merge conflicts.

---

## 1. Developer Ownership Matrix

| Developer | Primary Folder(s) | Screens / Modules Owned | Branch Prefix |
| :--- | :--- | :--- | :--- |
| **Dev 1 — Mobile Onboarding & Account** | `mobile_app/lib/screens/` (auth & profile), `mobile_app/lib/services/auth_service.dart` | Welcome, Sign In, Registration, CNIC (Test), OTP (Test), Privacy Consent, Forgot Password, Profile & Settings | `feature/dev1-mobile-auth` |
| **Dev 2 — Mobile Complaints & Citizen UX** | `mobile_app/lib/screens/` (home & complaints), `mobile_app/lib/widgets/` | Citizen Home, Categories, Describe Issue, Photo Upload, Location, Review, Success, My Complaints, Progress, Notifications, AI Assistant, Private Safety, Feedback, Saved Drafts | `feature/dev2-mobile-complaints` |
| **Dev 3 — Admin Web Portal** | `admin_web/` | All 16 Bootstrap HTML screens, `punjab-theme.css`, `layout.js`, `api.js`, `mock-data.js`, validation & CSV export | `feature/dev3-admin-web` |
| **Dev 4 — Backend & PostgreSQL** | `backend/`, `database/` | Django models, migrations, PostgreSQL `schema.sql`, DRF serializers/views/permissions, AI placeholders, seed script & unit tests | `feature/dev4-backend-db` |

---

## 2. Jira Epic & Task Plan

### Epic 1: Database & Backend Core (Dev 4)
- **CCS-101**: Configure PostgreSQL schema (`database/schema.sql`) and Django `settings.py` environment variables.
- **CCS-102**: Implement custom `User` model with roles (`citizen`, `dept_staff`, `field_worker`, `safety_officer`, `admin`) and auth endpoints (`/api/auth/register/`, `/api/auth/login/`, `/api/auth/verify-otp/`).
- **CCS-103**: Build `Department`, `Ward`, `DepartmentRoutingRule`, `ServiceProvider`, and `RepairCostReference` APIs.
- **CCS-104**: Implement `Complaint`, `ComplaintDraft`, `ProgressNote`, `ComplaintFeedback`, `FieldTask` APIs with `is_private` women's safety isolation.
- **CCS-105**: Add `Notification`, `AuditLog`, and `ai_placeholders` advisory endpoints + `seed_demo_data` command.

### Epic 2: Citizen Mobile App — Onboarding & Profile (Dev 1)
- **CCS-201**: Set up `app_theme.dart`, `app_routes.dart`, and `validators.dart` (CNIC `XXXXX-XXXXXXX-X`, PK phone `03XX-XXXXXXX`, password rules).
- **CCS-202**: Implement Welcome, Sign In, and Forgot Password screens connected to `AuthService`.
- **CCS-203**: Implement 3-step Registration wizard (Account -> Test CNIC -> Demo OTP `123456`) + Privacy & Consent screen.
- **CCS-204**: Implement Profile & Settings screen (language switch EN/UR, privacy controls, sign out).

### Epic 3: Citizen Mobile App — Complaint Lifecycle (Dev 2)
- **CCS-301**: Implement Citizen Home dashboard, Issue Categories (9 categories), and Saved Drafts screen.
- **CCS-302**: Implement 4-step Complaint Submission wizard (Describe -> Photo -> Location -> Review with false-report acknowledgement -> Success).
- **CCS-303**: Implement My Complaints list, Complaint Progress timeline, Feedback & Reopen Request, and Notifications screens.
- **CCS-304**: Implement Private Women Safety Report screen and bilingual AI Civic Assistant placeholder screen.

### Epic 4: Admin Web Portal (Dev 3)
- **CCS-401**: Build shared Bootstrap layout (`layout.js`, `punjab-theme.css`), navigation sidebar (16 screens), and API/mock fallback layer (`api.js`).
- **CCS-402**: Build Operations Overview, Complaint Queue, Complaint Detail, and Status & Progress Notes screens.
- **CCS-403**: Build AI Review & Duplicates, Map & Ward Mapping, Department Assignment, and Field Worker Task Board screens.
- **CCS-404**: Build User Management, Departments & Societies, AI KB, Analytics & Reports (CSV export), Hotspot Map, Budget & Provider Suggestions, Provider Directory, and Security & Audit Log screens.

---

## 3. GitHub Branch & Pull Request Workflow

1. **Protect `main` branch**: Never push directly to `main`. Always branch from `main` or `develop`.
2. **Create a feature branch per Jira ticket**:
   ```bash
   git checkout main
   git pull origin main
   git checkout -b feature/ccs-104-complaint-privacy
   ```
3. **Commit small, descriptive changes**:
   ```bash
   git add .
   git commit -m "CCS-104: enforce is_private filtering on general complaint queue"
   ```
4. **Push & open a Pull Request (PR)**:
   ```bash
   git push -u origin feature/ccs-104-complaint-privacy
   ```
   - Reference the Jira ticket ID (e.g., `CCS-104`) in the PR title.
   - Request at least **1 peer review** from another teammate (e.g., Dev 2 reviews Dev 1's PR; Dev 4 reviews Dev 3's API integration PR).
5. **PR Checklist**:
   - No `.env` or secret keys committed.
   - Women's safety `is_private` isolation preserved.
   - Code formatted (`dart format` / `black` or PEP8) and tested (`python manage.py test`).
