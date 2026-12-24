# System Architecture & Security Design

## 1. High-Level Architecture

```text
┌───────────────────────────┐      REST / JSON       ┌──────────────────────────────┐
│  Citizen Mobile App       │ ─────────────────────► │                              │
│  (Flutter & Dart)         │                        │  Django 5 + DRF Backend      │
│  22 Figma Citizen Screens │ ◄───────────────────── │  - Token Authentication      │
└───────────────────────────┘                        │  - Role-Based Permissions    │
                                                     │  - Privacy Isolation Layer   │
┌───────────────────────────┐      REST / JSON       │  - AI Placeholder Services   │
│  Admin Web Portal         │ ─────────────────────► │                              │
│  (HTML / Bootstrap / JS)  │                        └──────────────┬───────────────┘
│  16 Figma Admin Screens   │ ◄─────────────────────                │ ORM / psycopg
└───────────────────────────┘                                       ▼
                                                     ┌──────────────────────────────┐
                                                     │  PostgreSQL Database         │
                                                     │  Users, Complaints, Wards,   │
                                                     │  Departments, Providers,     │
                                                     │  Notes, Audits, AI Stubs     │
                                                     └──────────────────────────────┘
```

---

## 2. Role-Based Access Control (RBAC)

| Role (`User.role`) | Permitted Actions | Restricted From |
| :--- | :--- | :--- |
| `citizen` | Register, verify test OTP, submit complaints, save drafts, view **own** complaints, view **own** notifications, submit feedback/reopen, query AI assistant about own non-private complaints | Viewing other citizens' complaints, admin queue, user management, audit logs |
| `field_worker` | View tasks assigned to them (`FieldTask`), update task status (`in_progress` / `completed`), upload completion notes | Reassigning departments, viewing private women's safety reports, managing user roles |
| `dept_staff` | View general complaints for departments, review advisory AI predictions, update status, post progress notes, view analytics/hotspots | Accessing `is_private=True` (women's safety) complaints, modifying security audit logs |
| `safety_officer` | Authorized to view and handle `is_private=True` women's safety complaints and restricted safety workflows | Modifying system-wide user roles (reserved for `admin`) |
| `admin` | Full operational visibility, user & role management, department/provider/FAQ management, audit logs | Passwords and OTP hashes are **never** returned in any API or logged |

---

## 3. Sensitive Data & Women's Safety Isolation

1. **Private Flag (`is_private=True`)**: Any complaint submitted via the **Private Women Safety Report** screen or categorized as `womens_safety` automatically sets `is_private=True`.
2. **QuerySet Filtering**:
   - General complaint queue (`/api/complaints/`), hotspot maps (`/api/complaints/hotspots/`), analytics (`/api/complaints/analytics/`), and public/assistant endpoints explicitly filter `is_private=False` unless the requester is the owning citizen (on `/api/complaints/my/`) or an authorized `safety_officer` / `admin` on the dedicated restricted endpoint (`/api/complaints/safety-reports/`).
3. **AI Chatbot Guardrail**:
   - The placeholder AI Civic Assistant checks `is_private=False` before summarizing a citizen's complaint status and refuses to disclose sensitive safety report details in general chat responses.
4. **Credential Hygiene**:
   - Passwords use Django's PBKDF2 hashing.
   - Demo OTP codes (`123456`) and CNIC fields are marked `TEST_DATA_ONLY` and never stored in audit logs.
   - `AuditLog` records account actions, role changes, and status transitions without logging passwords, tokens, or OTPs.

---

## 4. AI Placeholder Strategy (Future Sprints)

All AI capabilities are isolated inside `backend/apps/ai_placeholders/services.py` so ML engineers can later drop in TensorFlow/OpenCV/LLM models without changing API contracts:
- `predict_category_and_severity(title, description, category)`: Deterministic keyword + confidence heuristic returning `{predicted_category, confidence, severity_estimate, priority_score, factors, is_ai_placeholder: true}`.
- `find_possible_duplicates(complaint)`: Simple spatial/category match returning candidate references for human review.
- `estimate_repair_budget(category, severity, ward)`: Calculates an advisory PKR min/max range using `RepairCostReference` rows.
- `generate_civic_assistant_reply(user, message, language)`: Matches `KnowledgeBaseFAQ` entries in English or Urdu (`en`/`ur`) and safely looks up the user's latest non-private complaint status.
