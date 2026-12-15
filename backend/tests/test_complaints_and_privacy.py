"""Tests ensuring strict privacy isolation for women's safety complaints."""

from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

from apps.accounts.models import User
from apps.complaints.models import Complaint


class ComplaintPrivacyTests(APITestCase):
    def setUp(self):
        self.citizen = User.objects.create_user(
            username="cit1", email="cit1@example.pk", password="StrongPass@123", role=User.Role.CITIZEN
        )
        self.other_citizen = User.objects.create_user(
            username="cit2", email="cit2@example.pk", password="StrongPass@123", role=User.Role.CITIZEN
        )
        self.dept_staff = User.objects.create_user(
            username="staff1", email="staff1@example.pk", password="StrongPass@123", role=User.Role.DEPT_STAFF
        )
        self.safety_officer = User.objects.create_user(
            username="safety1", email="safety1@example.pk", password="StrongPass@123", role=User.Role.SAFETY_OFFICER
        )

        self.public_complaint = Complaint.objects.create(
            citizen=self.citizen,
            category="pothole",
            title="Pothole on Main Road",
            description="Deep pothole",
            false_report_acknowledged=True,
        )
        self.private_complaint = Complaint.objects.create(
            citizen=self.citizen,
            category="womens_safety",
            title="Private Safety Report",
            description="Sensitive incident",
            false_report_acknowledged=True,
        )

    def test_womens_safety_automatically_marks_private(self):
        self.assertTrue(self.private_complaint.is_private)
        self.assertFalse(self.public_complaint.is_private)

    def test_general_queue_excludes_private_reports(self):
        self.client.force_authenticate(user=self.dept_staff)
        resp = self.client.get(reverse("complaint-list-create"))
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        refs = [item["reference"] for item in resp.data["results"]]
        self.assertIn(self.public_complaint.reference, refs)
        self.assertNotIn(self.private_complaint.reference, refs)

    def test_dept_staff_blocked_from_safety_reports_endpoint(self):
        self.client.force_authenticate(user=self.dept_staff)
        resp = self.client.get(reverse("complaint-safety-reports"))
        self.assertEqual(resp.status_code, status.HTTP_403_FORBIDDEN)

    def test_safety_officer_can_access_safety_reports_endpoint(self):
        self.client.force_authenticate(user=self.safety_officer)
        resp = self.client.get(reverse("complaint-safety-reports"))
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        refs = [item["reference"] for item in resp.data["results"]]
        self.assertIn(self.private_complaint.reference, refs)

    def test_other_citizen_cannot_track_complaint(self):
        self.client.force_authenticate(user=self.other_citizen)
        resp = self.client.get(reverse("complaint-track", kwargs={"reference": self.public_complaint.reference}))
        self.assertEqual(resp.status_code, status.HTTP_403_FORBIDDEN)
