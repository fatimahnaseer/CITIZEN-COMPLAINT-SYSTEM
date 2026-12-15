-- =============================================================================
-- Citizen Complaint System â€” Sample PostgreSQL Seed Data
-- =============================================================================
-- Simulated wards, departments, service providers, repair costs, and FAQs.
-- Run `python manage.py seed_demo_data` in backend/ to also seed hashed users
-- and linked sample complaints cleanly via Django ORM.
-- =============================================================================

INSERT INTO departments_ward (code, name, city, district, area_type, center_lat, center_lng, is_simulated)
VALUES
    ('LHR-W12', 'Ward 12 - Model Town', 'Lahore', 'Lahore', 'municipal_ward', 31.4839000, 74.3257000, TRUE),
    ('LHR-W13', 'Ward 13 - Faisal Town', 'Lahore', 'Lahore', 'municipal_ward', 31.4744000, 74.3046000, TRUE),
    ('LHR-W14', 'Ward 14 - Johar Town', 'Lahore', 'Lahore', 'housing_society', 31.4697000, 74.2728000, TRUE),
    ('RWP-W04', 'Ward 04 - Satellite Town', 'Rawalpindi', 'Rawalpindi', 'municipal_ward', 33.6368000, 73.0685000, TRUE)
ON CONFLICT (code) DO NOTHING;

INSERT INTO departments_department (name, organization_type, coverage_area, contact_email, is_simulated)
VALUES
    ('Roads & Infrastructure (Sample)', 'government_department', 'Lahore â€¢ Wards 12, 13, 14', 'roads.sample@punjab-ccs.demo', TRUE),
    ('Punjab Waste Management (Sample)', 'government_department', 'Lahore & Rawalpindi', 'waste.sample@punjab-ccs.demo', TRUE),
    ('WASA Water & Sanitation (Sample)', 'government_department', 'Lahore Municipal Wards', 'wasa.sample@punjab-ccs.demo', TRUE),
    ('Streetlight & Power Maintenance (Sample)', 'government_department', 'All Pilot Wards', 'power.sample@punjab-ccs.demo', TRUE),
    ('Model Town Housing Society Maintenance', 'housing_society', 'Model Town Blocks A-Q', 'society.mt@punjab-ccs.demo', TRUE),
    ('Women Safety & Protection Cell (Restricted)', 'government_department', 'Province-wide Confidential', 'safety.cell@punjab-ccs.demo', TRUE)
ON CONFLICT (name) DO NOTHING;

INSERT INTO departments_service_provider (name, service_category, coverage_area, contact_phone, rating, is_sample_data)
VALUES
    ('City Road Works', 'Road repair', 'Lahore â€¢ Model Town & Gulberg (Sample)', '+92-42-5550101', 4.50, TRUE),
    ('GreenLine Maintenance', 'Waste management', 'Lahore â€¢ Faisal Town & Johar Town (Sample)', '+92-42-5550102', 4.30, TRUE),
    ('AquaFlow Civic Contractors', 'Water & sewage', 'Lahore Municipal Wards (Sample)', '+92-42-5550103', 4.10, TRUE),
    ('BrightPunjab Electricals', 'Streetlight & electrical', 'Lahore & Rawalpindi (Sample)', '+92-42-5550104', 4.60, TRUE);

INSERT INTO departments_repair_cost_reference (category, severity, unit_description, min_cost_pkr, max_cost_pkr, source_label)
VALUES
    ('pothole', 'low', 'Minor asphalt patch (1 sq meter)', 6500, 12000, 'Sample Lahore PWD schedule'),
    ('pothole', 'medium', 'Standard road patch (2-4 sq meters)', 18000, 32000, 'Sample Lahore PWD schedule'),
    ('pothole', 'high', 'Major roadbed restoration', 45000, 85000, 'Sample Lahore PWD schedule'),
    ('garbage', 'medium', 'Solid waste clearance & sanitization trip', 8000, 15000, 'Sample waste contractor rate'),
    ('sewage', 'high', 'Drain desilting & line jetting', 22000, 48000, 'Sample sanitation rate'),
    ('water', 'medium', 'Supply pipe joint repair', 12000, 26000, 'Sample WASA reference'),
    ('streetlight', 'low', 'LED luminaire & wiring replacement', 7500, 16000, 'Sample municipal lighting rate');

INSERT INTO ai_placeholders_kb_faq (language, question, answer, topic, is_active)
VALUES
    ('en', 'How can I submit a complaint?', 'Select an issue category on Citizen Home, describe the issue, optionally attach a photo, confirm your location, and review before submitting.', 'submission', TRUE),
    ('en', 'How do I check my complaint status?', 'Open My Complaints or tap any complaint card to view the live timeline (Submitted, Under review, Assigned, Work in progress, Resolved).', 'tracking', TRUE),
    ('ur', 'Ù…ÛŒÚº Ø´Ú©Ø§ÛŒØª Ú©ÛŒØ³Û’ Ø¯Ø±Ø¬ Ú©Ø±Ø§Ø¤ÚºØŸ', 'ÛÙˆÙ… Ø§Ø³Ú©Ø±ÛŒÙ† Ø³Û’ Ù…Ø³Ø¦Ù„Û’ Ú©ÛŒ Ù‚Ø³Ù… Ù…Ù†ØªØ®Ø¨ Ú©Ø±ÛŒÚºØŒ ØªÙØµÛŒÙ„ Ù„Ú©Ú¾ÛŒÚºØŒ ØªØµÙˆÛŒØ± Ø´Ø§Ù…Ù„ Ú©Ø±ÛŒÚºØŒ Ù…Ù‚Ø§Ù… Ú©ÛŒ ØªØµØ¯ÛŒÙ‚ Ú©Ø±ÛŒÚº Ø§ÙˆØ± Ø¬Ù…Ø¹ Ú©Ø±Ø§Ø¦ÛŒÚºÛ”', 'submission', TRUE),
    ('ur', 'Ù…ÛŒØ±ÛŒ Ø´Ú©Ø§ÛŒØª Ú©ÛŒ Ù…ÙˆØ¬ÙˆØ¯Û ØµÙˆØ±ØªØ­Ø§Ù„ Ú©ÛŒØ§ ÛÛ’ØŸ', 'Ø§Ù¾Ù†ÛŒ Ø´Ú©Ø§ÛŒØ§Øª (My Complaints) Ù…ÛŒÚº Ø¬Ø§ Ú©Ø± Ø±ÛŒÙØ±Ù†Ø³ Ù†Ù…Ø¨Ø± Ù¾Ø± Ú©Ù„Ú© Ú©Ø±ÛŒÚº ØªØ§Ú©Û ØªØ§Ø²Û ØªØ±ÛŒÙ† Ù¾ÛŒØ´ Ø±ÙØª Ø¯ÛŒÚ©Ú¾ Ø³Ú©ÛŒÚºÛ”', 'tracking', TRUE);
