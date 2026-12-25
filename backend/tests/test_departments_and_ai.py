"""Tests for departments, service providers, and AI placeholder privacy guardrails."""

from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

from apps.accounts.models import User
from apps.ai_placeholders.models import KnowledgeBaseFAQ
from apps.complaints.models import Complaint


class DepartmentsAndAIPlaceholderTests(APITestCase):
    def setUp(self):
        self.citizen = User.objects.create_user(
            username="cit_ai", email="cit_ai@example.pk", password="StrongPass@123", role=User.Role.CITIZEN
        )
        self.staff = User.objects.create_user(
            username="staff_ai", email="staff_ai@example.pk", password="StrongPass@123", role=User.Role.DEPT_STAFF
        )
        KnowledgeBaseFAQ.objects.create(
            language="en",
            question="How can I submit a complaint?",
            answer="Select a category and follow the 4 steps.",
        )

    def test_ai_assistant_never_discloses_womens_safety_details(self):
        Complaint.objects.create(
            citizen=self.citizen,
            category="womens_safety",
            title="Secret safety issue",
            description="Sensitive details",
            false_report_acknowledged=True,
        )
        self.client.force_authenticate(user=self.citizen)
        resp = self.client.post(
            reverse("ai-assistant-chat"),
            {"message": "Tell me about women safety reports", "language": "en"},
            format="json",
        )
        self.assertEqual(resp.status_code, status.HTTP_200_OK)
        self.assertTrue(resp.data["is_ai_placeholder"])
        self.assertTrue(resp.data["privacy_filtered"])

    def test_staff_can_create_service_provider(self):
        self.client.force_authenticate(user=self.staff)
        resp = self.client.post(
            reverse("provider-list"),
            {
                "name": "Lahore Civic Works",
                "service_category": "Road repair",
                "coverage_area": "Model Town",
                "rating": "4.40",
            },
            format="json",
        )
        self.assertEqual(resp.status_code, status.HTTP_201_CREATED)
