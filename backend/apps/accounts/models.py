"""
Custom User model with role-based access control for Citizen Complaint System.

Developer notes (Dev 4):
- No live NADRA integration exists. `cnic_test_masked` stores masked/test values only.
- Passwords are always hashed by Django's AbstractUser; OTPs are never persisted in plaintext.
"""

from django.contrib.auth.models import AbstractUser
from django.db import models


class User(AbstractUser):
    """Application user supporting Citizens, Field Workers, Dept Staff, Safety Officers, and Admins."""

    class Role(models.TextChoices):
        CITIZEN = "citizen", "Citizen"
        FIELD_WORKER = "field_worker", "Field Worker"
        DEPT_STAFF = "dept_staff", "Department / Society Staff"
        SAFETY_OFFICER = "safety_officer", "Women Safety Officer"
        ADMIN = "admin", "System Administrator"

    class Language(models.TextChoices):
        ENGLISH = "en", "English"
        URDU = "ur", "Urdu"

    full_name = models.CharField(max_length=160, blank=True)
    email = models.EmailField(unique=True)
    phone_number = models.CharField(max_length=20, blank=True, db_index=True)
    role = models.CharField(max_length=20, choices=Role.choices, default=Role.CITIZEN, db_index=True)

    # TEST DATA ONLY: Stores masked CNIC (e.g., 35202-*******-1) without NADRA verification.
    cnic_test_masked = models.CharField(max_length=20, blank=True)
    district = models.CharField(max_length=80, default="Lahore")
    tehsil = models.CharField(max_length=80, blank=True)

    preferred_language = models.CharField(
        max_length=5,
        choices=Language.choices,
        default=Language.ENGLISH,
    )
    phone_verified = models.BooleanField(default=False)
    privacy_consent_accepted = models.BooleanField(default=False)
    gps_consent_accepted = models.BooleanField(default=False)

    def __str__(self):
        return f"{self.full_name or self.username} ({self.role})"

    @property
    def is_admin_role(self) -> bool:
        return self.role == self.Role.ADMIN or self.is_superuser

    @property
    def is_staff_member(self) -> bool:
        return self.role in {self.Role.ADMIN, self.Role.DEPT_STAFF, self.Role.SAFETY_OFFICER} or self.is_superuser

    @property
    def can_view_private_safety(self) -> bool:
        return self.role in {self.Role.ADMIN, self.Role.SAFETY_OFFICER} or self.is_superuser
