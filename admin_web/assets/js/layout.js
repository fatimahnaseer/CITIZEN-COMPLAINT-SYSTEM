/**
 * Reusable Admin Shell (Sidebar, Topbar, Auth Modal, Toasts, CSV Export).
 * Eliminates duplicated HTML boilerplate across all 16 admin screens and works
 * seamlessly both on `http://` and `file://`.
 */
window.PunjabLayout = (() => {
  const cfg = window.PUNJAB_CONFIG;

  function statusBadge(status) {
    const map = {
      submitted: "bg-secondary",
      review: "bg-warning text-dark",
      assigned: "bg-info text-dark",
      progress: "bg-primary",
      resolved: "bg-success",
      reopened: "bg-danger",
      open: "bg-secondary",
      in_progress: "bg-primary",
      completed: "bg-success",
      pending: "bg-warning text-dark",
      confirmed: "bg-success",
      approved: "bg-success",
      overridden: "bg-info text-dark",
      rejected: "bg-danger"
    };
    const cls = map[status] || "bg-secondary";
    return `<span class="badge ${cls} text-uppercase">${status.replace("_", " ")}</span>`;
  }

  function showToast(message, variant = "success") {
    let container = document.getElementById("punjab-toast-container");
    if (!container) {
      container = document.createElement("div");
      container.id = "punjab-toast-container";
      container.className = "toast-container position-fixed bottom-0 end-0 p-3";
      document.body.appendChild(container);
    }
    const toastEl = document.createElement("div");
    toastEl.className = `toast align-items-center text-bg-${variant} border-0 show`;
    toastEl.role = "alert";
    toastEl.innerHTML = `
      <div class="d-flex">
        <div class="toast-body">${message}</div>
        <button type="button" class="btn-close btn-close-white me-2 m-auto" onclick="this.closest('.toast').remove()"></button>
      </div>`;
    container.appendChild(toastEl);
    setTimeout(() => toastEl.remove(), 4000);
  }

  function exportCsv(filename, headers, rows) {
    const escape = (val) => `"${String(val ?? "").replace(/"/g, '""')}"`;
    const csv = [headers.map(escape).join(","), ...rows.map((r) => r.map(escape).join(","))].join("\n");
    const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
    const link = document.createElement("a");
    link.href = URL.createObjectURL(blob);
    link.download = filename;
    link.click();
    showToast(`Exported ${filename}`);
  }

  function renderNavLinks(activeFile) {
    return cfg.NAV_ITEMS.map(
      (item) =>
        `<a href="${item.file}" class="${item.file === activeFile ? "active" : ""}">
          <i class="bi ${item.icon}"></i>
          <span>${item.label}</span>
        </a>`
    ).join("");
  }

  function injectLoginModal() {
    if (document.getElementById("punjabLoginModal")) return;
    const modalHtml = `
      <div class="modal fade" id="punjabLoginModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
          <div class="modal-content">
            <div class="modal-header">
              <h5 class="modal-title fw-bold">Staff / Admin Sign In</h5>
              <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="punjabAdminLoginForm" class="modal-body">
              <div class="alert alert-light border small">
                Demo Staff: <code>admin@punjab-ccs.demo</code> / <code>Admin@123</code><br>
                Safety Officer: <code>safety.officer@punjab-ccs.demo</code> / <code>Safety@123</code>
              </div>
              <div class="mb-3">
                <label class="form-label">Email or Username</label>
                <input type="text" class="form-control" id="loginIdentifier" value="admin@punjab-ccs.demo" required>
              </div>
              <div class="mb-3">
                <label class="form-label">Password</label>
                <input type="password" class="form-control" id="loginPassword" value="Admin@123" required>
              </div>
              <div class="d-flex justify-content-end gap-2">
                <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                <button type="submit" class="btn btn-punjab">Sign In to API</button>
              </div>
            </form>
          </div>
        </div>
      </div>`;
    document.body.insertAdjacentHTML("beforeend", modalHtml);

    document.getElementById("punjabAdminLoginForm").addEventListener("submit", async (e) => {
      e.preventDefault();
      const id = document.getElementById("loginIdentifier").value.trim();
      const pw = document.getElementById("loginPassword").value;
      const res = await window.PunjabApi.login(id, pw);
      if (res.ok) {
        window.PunjabApi.setSession(res.data.token, res.data.user);
        showToast(`Signed in as ${res.data.user.full_name} (${res.data.user.role})`);
        bootstrap.Modal.getInstance(document.getElementById("punjabLoginModal")).hide();
        setTimeout(() => window.location.reload(), 500);
      } else {
        showToast(`API Sign-in failed (${res.error}). Offline prototype mode remains active.`, "warning");
      }
    });
  }

  function init({ activeFile, title, subtitle }) {
    const root = document.getElementById("app-shell");
    if (!root) return;
    const pageContent = root.innerHTML;
    const currentUser = window.PunjabApi.getUser();
    const userBadge = currentUser
      ? `${currentUser.full_name || currentUser.username} • ${currentUser.role}`
      : "Demo Admin • Offline Prototype";

    root.className = "app-shell";
    root.innerHTML = `
      <aside class="punjab-sidebar">
        <div class="punjab-brand">CITIZEN<small>COMPLAINT SYSTEM</small></div>
        <div class="sidebar-section-title">Admin Workspace (16)</div>
        <nav class="punjab-nav">${renderNavLinks(activeFile)}</nav>
      </aside>

      <div class="offcanvas offcanvas-start text-bg-dark" tabindex="-1" id="mobileSidebar" style="background-color: var(--punjab-deep);">
        <div class="offcanvas-header">
          <h5 class="offcanvas-title fw-bold">CITIZEN COMPLAINT SYSTEM</h5>
          <button type="button" class="btn-close btn-close-white" data-bs-dismiss="offcanvas"></button>
        </div>
        <div class="offcanvas-body">
          <nav class="punjab-nav">${renderNavLinks(activeFile)}</nav>
        </div>
      </div>

      <div class="app-main">
        <header class="punjab-topbar">
          <div class="d-flex align-items-center gap-2">
            <button class="btn btn-outline-success btn-sm d-lg-none" type="button" data-bs-toggle="offcanvas" data-bs-target="#mobileSidebar">
              <i class="bi bi-list"></i>
            </button>
            <strong class="text-success-emphasis">Citizen Complaint System</strong>
          </div>
          <div class="d-flex align-items-center gap-2 flex-wrap">
            <span id="apiStatusPill" class="badge badge-punjab-soft px-3 py-2">${userBadge}</span>
            ${
              currentUser
                ? `<button class="btn btn-sm btn-outline-secondary" id="punjabSignOutBtn">Sign out</button>`
                : `<button class="btn btn-sm btn-punjab" data-bs-toggle="modal" data-bs-target="#punjabLoginModal">API Sign in</button>`
            }
          </div>
        </header>

        <main class="punjab-content">
          <div class="mb-3">
            <h1 class="page-title">${title}</h1>
            <p class="page-subtitle">${subtitle}</p>
          </div>
          ${pageContent}
        </main>

        <footer class="punjab-footer">
          FYP Prototype • Simulated Department &amp; Provider Data • AI Suggestions Require Human Approval • Restricted Women's Safety Isolation Enforced
        </footer>
      </div>
    `;

    injectLoginModal();

    const signOutBtn = document.getElementById("punjabSignOutBtn");
    if (signOutBtn) {
      signOutBtn.addEventListener("click", () => {
        window.PunjabApi.clearSession();
        window.location.reload();
      });
    }

    // Check backend health silently
    fetch(`${cfg.API_BASE_URL}/health/`)
      .then((r) => {
        if (r.ok) {
          const pill = document.getElementById("apiStatusPill");
          if (pill && !currentUser) pill.textContent = "Backend Connected • Sign in for Live Data";
        }
      })
      .catch(() => {});
  }

  return { init, statusBadge, showToast, exportCsv };
})();
