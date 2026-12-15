"""
Idempotent management command to seed realistic Punjab demo data for all 38 screens.
Usage: python manage.py seed_demo_data
"""

from django.core.management.base import BaseCommand

from apps.accounts.models import User
from apps.ai_placeholders.models import KnowledgeBaseFAQ
from apps.ai_placeholders.services import create_placeholder_suggestions_for_complaint
from apps.complaints.models import Complaint, ComplaintDraft, FieldTask, ProgressNote
from apps.departments.models import (
    Department,
    DepartmentRoutingRule,
    RepairCostReference,
    ServiceProvider,
    Ward,
)
from apps.notifications.services import create_notification, log_audit_event


class Command(BaseCommand):
    help = "Seed sample users, wards, departments, providers, complaints, FAQs, and tasks."

    def handle(self, *args, **options):
        citizen = self._ensure_user(
            username="ayesha_khan",
            email="ayesha.khan@example.pk",
            full_name="Ayesha Khan",
            phone="03001234567",
            role=User.Role.CITIZEN,
            password="Citizen@123",
            cnic_masked="35202-*******-1",
            tehsil="Model Town",
        )
        admin = self._ensure_user(
            username="punjab_admin",
            email="admin@punjab-ccs.demo",
            full_name="Usman Tariq (Admin)",
            phone="03009990001",
            role=User.Role.ADMIN,
            password="Admin@123",
            is_staff=True,
            is_superuser=True,
        )
        staff = self._ensure_user(
            username="staff_roads",
            email="staff.roads@punjab-ccs.demo",
            full_name="Bilal Ahmed (Roads Staff)",
            phone="03009990002",
            role=User.Role.DEPT_STAFF,
            password="Staff@123",
        )
        worker = self._ensure_user(
            username="worker_ali",
            email="worker.ali@punjab-ccs.demo",
            full_name="Ali Raza (Field Worker)",
            phone="03009990003",
            role=User.Role.FIELD_WORKER,
            password="Worker@123",
        )
        self._ensure_user(
            username="safety_officer",
            email="safety.officer@punjab-ccs.demo",
            full_name="Sana Malik (Safety Officer)",
            phone="03009990004",
            role=User.Role.SAFETY_OFFICER,
            password="Safety@123",
        )

        ward12, _ = Ward.objects.get_or_create(
            code="LHR-W12",
            defaults={
                "name": "Ward 12 - Model Town",
                "city": "Lahore",
                "district": "Lahore",
                "area_type": "municipal_ward",
                "center_lat": "31.4839000",
                "center_lng": "74.3257000",
            },
        )
        ward13, _ = Ward.objects.get_or_create(
            code="LHR-W13",
            defaults={
                "name": "Ward 13 - Faisal Town",
                "city": "Lahore",
                "district": "Lahore",
                "area_type": "municipal_ward",
                "center_lat": "31.4744000",
                "center_lng": "74.3046000",
            },
        )
        ward14, _ = Ward.objects.get_or_create(
            code="LHR-W14",
            defaults={
                "name": "Ward 14 - Johar Town",
                "city": "Lahore",
                "district": "Lahore",
                "area_type": "housing_society",
                "center_lat": "31.4697000",
                "center_lng": "74.2728000",
            },
        )

        dept_roads, _ = Department.objects.get_or_create(
            name="Roads & Infrastructure (Sample)",
            defaults={
                "organization_type": "government_department",
                "coverage_area": "Lahore â€¢ Wards 12, 13, 14",
                "contact_email": "roads.sample@punjab-ccs.demo",
            },
        )
        dept_waste, _ = Department.objects.get_or_create(
            name="Punjab Waste Management (Sample)",
            defaults={
                "organization_type": "government_department",
                "coverage_area": "Lahore & Rawalpindi",
                "contact_email": "waste.sample@punjab-ccs.demo",
            },
        )
        dept_wasa, _ = Department.objects.get_or_create(
            name="WASA Water & Sanitation (Sample)",
            defaults={
                "organization_type": "government_department",
                "coverage_area": "Lahore Municipal Wards",
                "contact_email": "wasa.sample@punjab-ccs.demo",
            },
        )
        dept_safety, _ = Department.objects.get_or_create(
            name="Women Safety & Protection Cell (Restricted)",
            defaults={
                "organization_type": "government_department",
                "coverage_area": "Province-wide Confidential",
                "contact_email": "safety.cell@punjab-ccs.demo",
            },
        )

        DepartmentRoutingRule.objects.get_or_create(
            category="pothole",
            ward=ward12,
            defaults={"department": dept_roads, "default_team_name": "Maintenance Team A"},
        )
        DepartmentRoutingRule.objects.get_or_create(
            category="garbage",
            ward=None,
            defaults={"department": dept_waste, "default_team_name": "Sanitation Squad B"},
        )
        DepartmentRoutingRule.objects.get_or_create(
            category="water",
            ward=None,
            defaults={"department": dept_wasa, "default_team_name": "Pipeline Response Unit"},
        )

        ServiceProvider.objects.get_or_create(
            name="City Road Works",
            defaults={
                "service_category": "Road repair",
                "coverage_area": "Lahore â€¢ Model Town & Gulberg (Sample)",
                "contact_phone": "+92-42-5550101",
                "rating": "4.50",
            },
        )
        ServiceProvider.objects.get_or_create(
            name="GreenLine Maintenance",
            defaults={
                "service_category": "Waste management",
                "coverage_area": "Lahore â€¢ Faisal Town & Johar Town (Sample)",
                "contact_phone": "+92-42-5550102",
                "rating": "4.30",
            },
        )

        RepairCostReference.objects.get_or_create(
            category="pothole",
            severity="high",
            defaults={
                "unit_description": "Major roadbed & asphalt restoration",
                "min_cost_pkr": 45000,
                "max_cost_pkr": 85000,
                "source_label": "Sample Lahore PWD schedule",
            },
        )
        RepairCostReference.objects.get_or_create(
            category="garbage",
            severity="medium",
            defaults={
                "unit_description": "Solid waste clearance trip",
                "min_cost_pkr": 8000,
                "max_cost_pkr": 15000,
                "source_label": "Sample contractor schedule",
            },
        )

        c1, created1 = Complaint.objects.get_or_create(
            reference="CCS-2026-00482",
            defaults={
                "citizen": citizen,
                "category": "pothole",
                "title": "Large pothole near Model Town Link Road",
                "description": "Deep crater causing traffic bottlenecks and bike accidents near C-Block signal.",
                "address": "Model Town Link Road, Block C, Lahore",
                "latitude": "31.4839000",
                "longitude": "74.3257000",
                "ward": ward12,
                "department": dept_roads,
                "assigned_team": "Maintenance Team A",
                "status": "review",
                "priority": "high",
                "false_report_acknowledged": True,
            },
        )
        c2, _ = Complaint.objects.get_or_create(
            reference="CCS-2026-00481",
            defaults={
                "citizen": citizen,
                "category": "garbage",
                "title": "Overflowing waste bin in Faisal Town",
                "description": "Uncollected garbage pile outside market lane for 3 days.",
                "address": "Main Boulevard, Faisal Town, Lahore",
                "latitude": "31.4744000",
                "longitude": "74.3046000",
                "ward": ward13,
                "department": dept_waste,
                "assigned_team": "Sanitation Squad B",
                "status": "assigned",
                "priority": "medium",
                "false_report_acknowledged": True,
            },
        )
        c3, _ = Complaint.objects.get_or_create(
            reference="CCS-2026-00480",
            defaults={
                "citizen": citizen,
                "category": "water",
                "title": "Main water supply pipe leak in Johar Town",
                "description": "Clean water leaking continuously near Phase 2 corner.",
                "address": "G1 Market, Johar Town, Lahore",
                "latitude": "31.4697000",
                "longitude": "74.2728000",
                "ward": ward14,
                "department": dept_wasa,
                "assigned_team": "Pipeline Response Unit",
                "status": "resolved",
                "priority": "medium",
                "false_report_acknowledged": True,
            },
        )
        Complaint.objects.get_or_create(
            reference="CCS-2026-WS001",
            defaults={
                "citizen": citizen,
                "category": "womens_safety",
                "title": "Confidential dark alley harassment concern",
                "description": "Broken lights near bus stop creating unsafe conditions at dusk.",
                "address": "Confidential Location â€” Ward 12",
                "ward": ward12,
                "department": dept_safety,
                "status": "review",
                "priority": "urgent",
                "is_private": True,
                "false_report_acknowledged": True,
            },
        )

        if created1:
            ProgressNote.objects.create(
                complaint=c1,
                author=staff,
                note="Inspection scheduled; repair team requested for morning slot.",
                status_snapshot="review",
                is_internal=False,
            )
            FieldTask.objects.get_or_create(
                complaint=c1,
                defaults={
                    "assigned_worker": worker,
                    "task_title": "Inspect and patch Model Town pothole",
                    "status": "open",
                },
            )
            create_placeholder_suggestions_for_complaint(c1)
            create_placeholder_suggestions_for_complaint(c2)
            create_placeholder_suggestions_for_complaint(c3)
            create_notification(
                recipient=citizen,
                complaint=c1,
                title="CCS-2026-00482 is Under Review",
                message="Roads & Infrastructure (Sample) has queued your report for inspection.",
            )
            log_audit_event(
                actor=admin,
                action="demo_seed_completed",
                target_type="System",
                detail="Seeded initial demo records for FYP prototype.",
            )

        ComplaintDraft.objects.get_or_create(
            citizen=citizen,
            title="Streetlight flicker near Park Gate",
            defaults={
                "category": "streetlight",
                "description": "Two street poles are off since Tuesday evening.",
                "address": "Model Town Park Gate 2",
            },
        )

        KnowledgeBaseFAQ.objects.get_or_create(
            language="en",
            question="How can I submit a complaint?",
            defaults={
                "answer": "Tap Report a Civic Issue on Citizen Home, choose a category, describe the problem, optionally upload a photo, confirm your location, and submit.",
                "topic": "submission",
            },
        )
        KnowledgeBaseFAQ.objects.get_or_create(
            language="ur",
            question="Ù…ÛŒÚº Ø´Ú©Ø§ÛŒØª Ú©ÛŒØ³Û’ Ø¯Ø±Ø¬ Ú©Ø±Ø§Ø¤ÚºØŸ",
            defaults={
                "answer": "ÛÙˆÙ… Ø§Ø³Ú©Ø±ÛŒÙ† Ù¾Ø± Ù…Ø³Ø¦Ù„Û’ Ú©ÛŒ Ù‚Ø³Ù… Ù…Ù†ØªØ®Ø¨ Ú©Ø±ÛŒÚºØŒ ØªÙØµÛŒÙ„ Ù„Ú©Ú¾ÛŒÚºØŒ ØªØµÙˆÛŒØ± Ø§ÙˆØ± Ù…Ù‚Ø§Ù… Ø´Ø§Ù…Ù„ Ú©Ø±ÛŒÚº Ø§ÙˆØ± Ø¬Ù…Ø¹ Ú©Ø±Ø§Ø¦ÛŒÚºÛ”",
                "topic": "submission",
            },
        )

        self.stdout.write(self.style.SUCCESS("Successfully seeded Citizen Complaint System demo data."))

    def _ensure_user(
        self,
        *,
        username,
        email,
        full_name,
        phone,
        role,
        password,
        cnic_masked="",
        tehsil="",
        is_staff=False,
        is_superuser=False,
    ):
        user, created = User.objects.get_or_create(
            username=username,
            defaults={
                "email": email,
                "full_name": full_name,
                "phone_number": phone,
                "role": role,
                "cnic_test_masked": cnic_masked,
                "district": "Lahore",
                "tehsil": tehsil,
                "phone_verified": True,
                "privacy_consent_accepted": True,
                "gps_consent_accepted": True,
                "is_staff": is_staff,
                "is_superuser": is_superuser,
            },
        )
        if created:
            user.set_password(password)
            user.save()
        return user
