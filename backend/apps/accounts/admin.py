from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin

from .models import User


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    list_display = ("username", "full_name", "email", "phone_number", "role", "phone_verified", "is_active")
    list_filter = ("role", "phone_verified", "is_active", "district")
    fieldsets = BaseUserAdmin.fieldsets + (
        (
            "Citizen Profile",
            {
                "fields": (
                    "full_name",
                    "phone_number",
                    "role",
                    "cnic_test_masked",
                    "district",
                    "tehsil",
                    "preferred_language",
                    "phone_verified",
                    "privacy_consent_accepted",
                    "gps_consent_accepted",
                )
            },
        ),
    )
