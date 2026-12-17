# Admin Web Portal (`admin_web/`)

Responsive 16-screen admin portal built with **HTML5, CSS3, Bootstrap 5.3, and Vanilla ES6+ JavaScript** following the approved Citizen Complaint System Figma theme.

## Structure
- `01-operations-overview.html` through `16-security-and-audit-log.html` â€” All 16 admin portal screens.
- `assets/css/punjab-theme.css` â€” Approved Figma palette (`#08613F`, `#06452F`, `#D6AB4A`, `#F4F7F4`) and responsive layout overrides.
- `assets/js/config.js` â€” API base URL & navigation registry.
- `assets/js/mock-data.js` â€” Sample Punjab datasets used when Django is offline.
- `assets/js/api.js` â€” REST API client with automatic Token header and offline mock fallback.
- `assets/js/layout.js` â€” Shared sidebar, topbar, role sign-in modal, toast notifications, and CSV export utility.

## How to Run
- **Option A (Static server â€” recommended):**
  ```bash
  cd admin_web
  python -m http.server 5500
  ```
  Open `http://127.0.0.1:5500/01-operations-overview.html`.
- **Option B (Direct file):**
  Double-click `01-operations-overview.html` in your browser.
