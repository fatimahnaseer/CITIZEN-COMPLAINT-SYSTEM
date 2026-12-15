/**
 * Offline prototype sample datasets matching backend `seed_demo_data`.
 * Automatically used if the Django REST API is not reachable locally.
 */
window.PUNJAB_MOCK_DATA = {
  analytics: {
    total_complaints: 1284,
    under_review: 186,
    resolved_month: 842,
    overdue: 27,
    by_category: [
      { category: "Road / pothole", count: 412, pct: 32 },
      { category: "Garbage", count: 318, pct: 25 },
      { category: "Water leakage", count: 220, pct: 17 },
      { category: "Sewage overflow", count: 190, pct: 15 },
      { category: "Streetlight", count: 144, pct: 11 }
    ],
    by_ward: [
      { ward: "Ward 12 - Model Town", open: 42, resolved: 298, avgDays: 2.4 },
      { ward: "Ward 13 - Faisal Town", open: 31, resolved: 215, avgDays: 2.9 },
      { ward: "Ward 14 - Johar Town", open: 26, resolved: 189, avgDays: 3.1 }
    ]
  },
  complaints: [
    {
      id: 1,
      reference: "CCS-2026-00482",
      category: "pothole",
      category_display: "Road / pothole",
      title: "Large pothole near Model Town Link Road",
      description: "Deep crater causing traffic bottlenecks and bike accidents near C-Block signal.",
      address: "Model Town Link Road, Block C, Lahore",
      latitude: "31.4839",
      longitude: "74.3257",
      ward_name: "Ward 12 - Model Town",
      department_name: "Roads & Infrastructure (Sample)",
      assigned_team: "Maintenance Team A",
      status: "review",
      status_display: "Under review",
      priority: "high",
      citizen_name: "Ayesha Khan",
      created_at: "2026-12-10T09:15:00Z",
      progress_notes: [
        { author_name: "Bilal Ahmed", note: "Inspection completed; repair team requested.", created_at: "2026-12-11T11:30:00Z", is_internal: false },
        { author_name: "Usman Tariq", note: "Internal: coordinate with Model Town society gate.", created_at: "2026-12-11T14:00:00Z", is_internal: true }
      ]
    },
    {
      id: 2,
      reference: "CCS-2026-00481",
      category: "garbage",
      category_display: "Garbage",
      title: "Overflowing waste bin in Faisal Town",
      description: "Uncollected garbage pile outside market lane for 3 days.",
      address: "Main Boulevard, Faisal Town, Lahore",
      latitude: "31.4744",
      longitude: "74.3046",
      ward_name: "Ward 13 - Faisal Town",
      department_name: "Punjab Waste Management (Sample)",
      assigned_team: "Sanitation Squad B",
      status: "assigned",
      status_display: "Assigned",
      priority: "medium",
      citizen_name: "Hamza Sheikh",
      created_at: "2026-12-09T16:40:00Z",
      progress_notes: []
    },
    {
      id: 3,
      reference: "CCS-2026-00480",
      category: "water",
      category_display: "Water leakage",
      title: "Main water supply pipe leak in Johar Town",
      description: "Clean water leaking continuously near Phase 2 G1 Market corner.",
      address: "G1 Market, Johar Town, Lahore",
      latitude: "31.4697",
      longitude: "74.2728",
      ward_name: "Ward 14 - Johar Town",
      department_name: "WASA Water & Sanitation (Sample)",
      assigned_team: "Pipeline Response Unit",
      status: "submitted",
      status_display: "Submitted",
      priority: "medium",
      citizen_name: "Sara Iqbal",
      created_at: "2026-12-08T12:10:00Z",
      progress_notes: []
    },
    {
      id: 4,
      reference: "CCS-2026-00475",
      category: "streetlight",
      category_display: "Streetlight",
      title: "Non-functional streetlights along Canal Bank",
      description: "Five consecutive LED poles out near Campus bridge.",
      address: "Canal Bank Road, Ward 12, Lahore",
      latitude: "31.4910",
      longitude: "74.3112",
      ward_name: "Ward 12 - Model Town",
      department_name: "Streetlight & Power Maintenance (Sample)",
      assigned_team: "Electrical Crew 2",
      status: "resolved",
      status_display: "Resolved",
      priority: "low",
      citizen_name: "Omar Farooq",
      created_at: "2026-12-05T19:00:00Z",
      progress_notes: []
    }
  ],
  aiReviews: [
    {
      id: 1,
      complaint_reference: "CCS-2026-00482",
      complaint_title: "Large pothole near Model Town Link Road",
      predicted_category: "pothole",
      confidence_label: "0.91 (Mock Placeholder)",
      severity_estimate: "high",
      priority_suggestion: "high",
      possible_duplicate_ref: "CCS-2026-00440",
      contributing_factors: "Road surface damage keywords + GPS cluster in Ward 12.",
      human_decision: "pending"
    },
    {
      id: 2,
      complaint_reference: "CCS-2026-00481",
      complaint_title: "Overflowing waste bin in Faisal Town",
      predicted_category: "garbage",
      confidence_label: "0.87 (Mock Placeholder)",
      severity_estimate: "medium",
      priority_suggestion: "medium",
      possible_duplicate_ref: "",
      contributing_factors: "Waste accumulation keywords; no nearby duplicate found.",
      human_decision: "confirmed"
    }
  ],
  wards: [
    { id: 1, code: "LHR-W12", name: "Ward 12 - Model Town", city: "Lahore", area_type: "municipal_ward", matched_count: 14 },
    { id: 2, code: "LHR-W13", name: "Ward 13 - Faisal Town", city: "Lahore", area_type: "municipal_ward", matched_count: 9 },
    { id: 3, code: "LHR-W14", name: "Ward 14 - Johar Town", city: "Lahore", area_type: "housing_society", matched_count: 7 }
  ],
  departments: [
    { id: 1, name: "Roads & Infrastructure (Sample)", organization_type: "government_department", coverage_area: "Lahore • Wards 12, 13, 14", categories: "pothole, parking" },
    { id: 2, name: "Punjab Waste Management (Sample)", organization_type: "government_department", coverage_area: "Lahore & Rawalpindi", categories: "garbage" },
    { id: 3, name: "WASA Water & Sanitation (Sample)", organization_type: "government_department", coverage_area: "Lahore Municipal Wards", categories: "water, sewage" },
    { id: 4, name: "Model Town Housing Society Maintenance", organization_type: "housing_society", coverage_area: "Model Town Blocks A-Q", categories: "streetlight, garbage" }
  ],
  users: [
    { id: 1, full_name: "Ayesha Khan", email: "ayesha.khan@example.pk", phone_number: "03001234567", role: "citizen", is_active: true },
    { id: 2, full_name: "Bilal Ahmed", email: "staff.roads@punjab-ccs.demo", phone_number: "03009990002", role: "dept_staff", is_active: true },
    { id: 3, full_name: "Ali Raza", email: "worker.ali@punjab-ccs.demo", phone_number: "03009990003", role: "field_worker", is_active: true },
    { id: 4, full_name: "Sana Malik", email: "safety.officer@punjab-ccs.demo", phone_number: "03009990004", role: "safety_officer", is_active: true },
    { id: 5, full_name: "Usman Tariq", email: "admin@punjab-ccs.demo", phone_number: "03009990001", role: "admin", is_active: true }
  ],
  fieldTasks: [
    { id: 1, complaint_reference: "CCS-2026-00482", task_title: "Inspect and patch Model Town pothole", complaint_address: "Model Town Link Road, Block C", worker_name: "Ali Raza", status: "open" },
    { id: 2, complaint_reference: "CCS-2026-00481", task_title: "Clear overflowing bin & sanitize", complaint_address: "Main Boulevard, Faisal Town", worker_name: "Ali Raza", status: "in_progress" },
    { id: 3, complaint_reference: "CCS-2026-00475", task_title: "Replace 5 LED streetlamps", complaint_address: "Canal Bank Road, Ward 12", worker_name: "Electrical Crew 2", status: "completed" }
  ],
  faqs: [
    { id: 1, language: "en", topic: "submission", question: "How can I submit a complaint?", answer: "Select an issue category on Citizen Home, describe the issue, add a photo, confirm location, and submit." },
    { id: 2, language: "ur", topic: "submission", question: "میں شکایت کیسے درج کراؤں؟", answer: "ہوم اسکرین سے مسئلے کی قسم منتخب کریں، تفصیل لکھیں، تصویر شامل کریں اور جمع کرائیں۔" },
    { id: 3, language: "en", topic: "privacy", question: "Are women safety reports visible publicly?", answer: "No. Women safety reports are flagged private and restricted exclusively to authorized safety personnel." }
  ],
  budgetSuggestions: [
    { id: 1, complaint_reference: "CCS-2026-00482", complaint_title: "Large pothole near Model Town Link Road", estimated_min_pkr: 45000, estimated_max_pkr: 85000, provider_name: "City Road Works", estimate_factors: "Category=pothole, Severity=high, Sample PWD schedule", approval_status: "pending" },
    { id: 2, complaint_reference: "CCS-2026-00481", complaint_title: "Overflowing waste bin in Faisal Town", estimated_min_pkr: 8000, estimated_max_pkr: 15000, provider_name: "GreenLine Maintenance", estimate_factors: "Category=garbage, Severity=medium, Sample rate", approval_status: "approved" }
  ],
  providers: [
    { id: 1, name: "City Road Works", service_category: "Road repair", coverage_area: "Lahore • Model Town & Gulberg (Sample)", contact_phone: "+92-42-5550101", rating: "4.50" },
    { id: 2, name: "GreenLine Maintenance", service_category: "Waste management", coverage_area: "Lahore • Faisal Town & Johar Town (Sample)", contact_phone: "+92-42-5550102", rating: "4.30" },
    { id: 3, name: "AquaFlow Civic Contractors", service_category: "Water & sewage", coverage_area: "Lahore Municipal Wards (Sample)", contact_phone: "+92-42-5550103", rating: "4.10" }
  ],
  repairCosts: [
    { id: 1, category: "pothole", severity: "high", unit_description: "Major roadbed & asphalt restoration", min_cost_pkr: 45000, max_cost_pkr: 85000, source_label: "Sample Lahore PWD schedule" },
    { id: 2, category: "garbage", severity: "medium", unit_description: "Solid waste clearance & sanitization trip", min_cost_pkr: 8000, max_cost_pkr: 15000, source_label: "Sample waste contractor rate" },
    { id: 3, category: "water", severity: "medium", unit_description: "Supply pipe joint repair", min_cost_pkr: 12000, max_cost_pkr: 26000, source_label: "Sample WASA reference" }
  ],
  auditLogs: [
    { id: 1, actor_name: "Usman Tariq", action: "user_role_or_status_updated", target_type: "User", target_id: "2", detail: "role: citizen -> dept_staff", created_at: "2026-12-15T10:12:00Z" },
    { id: 2, actor_name: "Anonymous / System", action: "sign_in_failed", target_type: "Auth", target_id: "unknown@demo", detail: "Failed sign-in attempt (credentials not logged).", created_at: "2026-12-15T11:04:00Z" },
    { id: 3, actor_name: "Sana Malik", action: "safety_queue_accessed", target_type: "SafetyReports", target_id: "", detail: "Authorized personnel accessed restricted women's safety report list.", created_at: "2026-12-15T12:20:00Z" }
  ]
};
