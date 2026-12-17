/**
 * Global configuration and 16-screen navigation registry for Admin Web Portal.
 */
window.PUNJAB_CONFIG = {
  API_BASE_URL: "http://127.0.0.1:8000/api",
  TOKEN_STORAGE_KEY: "punjab_admin_token",
  USER_STORAGE_KEY: "punjab_admin_user",
  NAV_ITEMS: [
    { file: "01-operations-overview.html", label: "Operations overview", icon: "bi-speedometer2" },
    { file: "02-complaint-queue.html", label: "Complaint queue", icon: "bi-inbox" },
    { file: "03-complaint-detail.html", label: "Complaint detail", icon: "bi-file-earmark-text" },
    { file: "04-ai-review-and-duplicates.html", label: "AI review & duplicates", icon: "bi-cpu" },
    { file: "05-map-and-ward-mapping.html", label: "Map & ward mapping", icon: "bi-geo-alt" },
    { file: "06-department-assignment.html", label: "Department assignment", icon: "bi-diagram-3" },
    { file: "07-status-and-progress-notes.html", label: "Status & progress notes", icon: "bi-journal-check" },
    { file: "08-user-and-access-management.html", label: "User & access management", icon: "bi-people" },
    { file: "09-departments-and-societies.html", label: "Departments & societies", icon: "bi-building" },
    { file: "10-field-worker-task-board.html", label: "Field worker task board", icon: "bi-tools" },
    { file: "11-ai-assistant-knowledge-base.html", label: "AI assistant knowledge base", icon: "bi-chat-square-text" },
    { file: "12-analytics-and-reports.html", label: "Analytics & reports", icon: "bi-bar-chart-line" },
    { file: "13-hotspot-map.html", label: "Hotspot map", icon: "bi-fire" },
    { file: "14-budget-and-provider-suggestions.html", label: "Budget & provider suggestions", icon: "bi-cash-coin" },
    { file: "15-provider-directory-and-cost-data.html", label: "Provider directory & cost data", icon: "bi-truck" },
    { file: "16-security-and-audit-log.html", label: "Security & audit log", icon: "bi-shield-lock" }
  ]
};
