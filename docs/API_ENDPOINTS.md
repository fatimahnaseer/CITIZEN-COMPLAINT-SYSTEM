# REST API Reference

Base URL (local dev): `http://127.0.0.1:8000/api/`
Authentication header for protected routes: `Authorization: Token <your-token>`

---

## 1. Health & Meta
- `GET /api/health/` — Public health check returning service status and simulation flags.

## 2. Authentication & Accounts (`/api/auth/`)
- `POST /api/auth/register/` — Create citizen account (Step 1).
- `POST /api/auth/cnic/` — Save **test-only** CNIC/District/Tehsil fields (Step 2, no NADRA call).
- `POST /api/auth/verify-otp/` — Verify mock phone OTP (`123456` demo code, Step 3).
- `POST /api/auth/consent/` — Record privacy & GPS consent acceptance.
- `POST /api/auth/login/` — Authenticate via email/phone/username + password; returns DRF token & user profile.
- `POST /api/auth/logout/` — Revoke current token.
- `POST /api/auth/forgot-password/` — Simulated password reset flow (demo verification code `123456`).
- `GET/PATCH /api/auth/profile/` — View or update signed-in citizen's profile & language (`en`/`ur`).
- `GET/PATCH /api/auth/users/` — *(Admin only)* List/search users, update role or `is_active` status (never exposes passwords or OTPs).

## 3. Complaints & Tracking (`/api/complaints/`)
- `GET /api/complaints/` — *(Staff/Admin)* General complaint queue (`is_private=False` enforced). Supports `?category=`, `?status=`, `?search=`, `?ward=`.
- `POST /api/complaints/` — *(Authenticated)* Submit a new complaint (auto-generates `CCS-2026-XXXXX` reference, creates advisory AI suggestion, sets `is_private=True` if `womens_safety`).
- `GET /api/complaints/my/` — *(Citizen)* List only the signed-in citizen's own complaints.
- `GET /api/complaints/track/<reference>/` — *(Owner or authorized Staff)* Track complaint progress and citizen-visible notes by reference number.
- `GET /api/complaints/safety-reports/` — *(Safety Officer or Admin only)* Restricted list of `is_private=True` women's safety reports.
- `GET/PATCH /api/complaints/<id>/` — Retrieve or update complaint status/department/ward (`is_private` access checked).
- `POST /api/complaints/<id>/progress-notes/` — *(Staff/Admin)* Add internal or citizen-visible progress note and optionally trigger citizen notification.
- `POST /api/complaints/<id>/feedback/` — *(Citizen Owner)* Submit resolution rating, feedback, or reopen request.
- `GET/POST/DELETE /api/complaints/drafts/` — *(Citizen)* Manage saved complaint drafts.
- `GET/PATCH /api/complaints/tasks/` — *(Field Worker / Staff / Admin)* Field worker task board (`open`, `in_progress`, `completed`).
- `GET /api/complaints/analytics/` — *(Staff/Admin)* Operations KPIs, category distribution, ward performance (excludes `is_private`).
- `GET /api/complaints/hotspots/` — *(Staff/Admin)* Aggregated recurring complaint areas (excludes `is_private`).

## 4. Departments, Wards & Providers (`/api/departments/`, `/api/providers/`)
- `GET/POST /api/departments/wards/` — List or create Punjab wards / housing societies.
- `GET/POST/PATCH /api/departments/` — Simulated government departments & housing societies.
- `GET/POST /api/departments/routing-rules/` — Category + ward -> department routing rules.
- `GET/POST /api/providers/` — Simulated service providers & coverage areas.
- `GET/POST /api/providers/repair-costs/` — Reference repair cost dataset in PKR.

## 5. Notifications & Audit Logs (`/api/notifications/`)
- `GET /api/notifications/` — *(Authenticated)* Signed-in user's notifications.
- `POST /api/notifications/<id>/mark-read/` — Mark notification read/unread.
- `GET /api/notifications/audit-logs/` — *(Admin / Safety Officer)* Security & status audit trail (no passwords/OTPs).

## 6. AI Placeholders (`/api/ai/`)
- `GET /api/ai/reviews/` — *(Staff/Admin)* List advisory AI category/severity/duplicate suggestions.
- `POST /api/ai/reviews/<id>/decide/` — *(Staff/Admin)* Human confirm or override AI suggestion.
- `GET/POST /api/ai/budget-suggestions/` — *(Staff/Admin)* Advisory PKR repair budget & provider suggestions with human approval.
- `GET/POST /api/ai/faqs/` — Bilingual EN/UR knowledge base entries.
- `POST /api/ai/assistant/chat/` — *(Authenticated)* Bilingual mock chatbot (never reveals women's safety details).

---

## Sample Demo Credentials (`seed_demo_data`)

| Role | Username / Email | Password | Notes |
| :--- | :--- | :--- | :--- |
| Citizen | `ayesha.khan@example.pk` | `Citizen@123` | Owns sample complaints + 1 private safety report |
| Admin | `admin@punjab-ccs.demo` | `Admin@123` | Full admin web portal access |
| Dept Staff | `staff.roads@punjab-ccs.demo` | `Staff@123` | Roads & Infrastructure (no private safety access) |
| Field Worker | `worker.ali@punjab-ccs.demo` | `Worker@123` | Field task board access |
| Safety Officer | `safety.officer@punjab-ccs.demo` | `Safety@123` | Authorized for restricted women's safety queue |
