"""Tests for registration, test CNIC/OTP onboarding, login, and role-based permissions."""

from django.urls import reverse
from rest_framework import status
from rest_framework.test import APITestCase

from apps.accounts.models import User


class AuthAndRoleTests(APITestCase):
    def test_citizen_registration_cnic_otp_and_consent_flow(self):
        # Step 1: Register citizen
        reg_resp = self.client.post(
            reverse("auth-register"),
            {
                "full_name": "Zainab Bibi",
                "email": "zainab@example.pk",
                "phone_number": "0301-7654321",
                "password": "StrongPass@123",
                "confirm_password": "StrongPass@123",
            },
            format="json",
        )
        self.assertEqual(reg_resp.status_code, status.HTTP_201_CREATED)
        token = reg_resp.data["token"]
        self.client.credentials(HTTP_AUTHORIZATION=f"Token {token}")

        # Step 2: Test CNIC details (no NADRA)
        cnic_resp = self.client.post(
            reverse("auth-cnic-test"),
            {"cnic": "35202-1234567-1", "district": "Lahore", "tehsil": "Model Town"},
            format="json",
        )
        self.assertEqual(cnic_resp.status_code, status.HTTP_200_OK)
        self.assertEqual(cnic_resp.data["user"]["cnic_test_masked"], "35202-*******-1")

        # Step 3: Demo OTP verification
        bad_otp = self.client.post(reverse("auth-verify-otp"), {"otp_code": "000000"}, format="json")
        self.assertEqual(bad_otp.status_code, status.HTTP_400_BAD_REQUEST)

        good_otp = self.client.post(reverse("auth-verify-otp"), {"otp_code": "123456"}, format="json")
        self.assertEqual(good_otp.status_code, status.HTTP_200_OK)
        self.assertTrue(good_otp.data["user"]["phone_verified"])

    def test_citizen_cannot_access_admin_user_list(self):
        citizen = User.objects.create_user(
            username="citizen1",
            email="citizen1@example.pk",
            password="StrongPass@123",
            role=User.Role.CITIZEN,
        )
        self.client.force_authenticate(user=citizen)
        resp = self.client.get(reverse("admin-user-list"))
        self.assertEqual(resp.status_code, status.HTTP_403_FORBIDDEN)
