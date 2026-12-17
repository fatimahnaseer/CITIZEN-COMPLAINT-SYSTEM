# Backend REST API (Django & Django REST Framework)

## Setup Instructions
1. Create and activate a Python 3.11+ virtual environment:
   ```bash
   python -m venv .venv
   # Windows: .venv\Scripts\activate
   # Linux/macOS: source .venv/bin/activate
   ```
2. Install dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Configure `.env`:
   Copy `../.env.example` to `.env` inside `backend/`.
   - For **PostgreSQL** (recommended): set `DB_ENGINE=postgresql` and matching Postgres credentials.
   - For **quick local startup without Postgres**: set `DB_ENGINE=sqlite`.
4. Run migrations & seed demo data:
   ```bash
   python manage.py makemigrations accounts departments complaints notifications ai_placeholders
   python manage.py migrate
   python manage.py seed_demo_data
   ```
5. Start development server:
   ```bash
   python manage.py runserver
   ```
6. Run automated tests:
   ```bash
   python manage.py test
   ```

## Apps Overview
- `apps/accounts`: Custom `User` with roles, test CNIC/OTP flow, Token Auth, and RBAC permissions.
- `apps/departments`: Simulated Punjab wards, departments, housing societies, service providers, and PKR cost datasets.
- `apps/complaints`: Complaint CRUD, tracking, drafts, progress notes, field tasks, feedback, analytics, and `is_private` safety isolation.
- `apps/notifications`: Citizen notifications and non-credential security audit logs.
- `apps/ai_placeholders`: Clearly labeled mock AI triage, duplicate hints, PKR budget estimates, and bilingual EN/UR assistant.
