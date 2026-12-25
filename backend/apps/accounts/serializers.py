"""Serializers and validators for authentication, test CNIC/OTP onboarding, and user management."""

import re

from django.contrib.auth import authenticate
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers

from .models import User

PHONE_REGEX = re.compile(r"^(?:\+92|0)?3\d{2}-?\d{7}$")
CNIC_REGEX = re.compile(r"^\d{5}-\d{7}-\d$")


def normalize_phone(value: str) -> str:
    """Normalize Pakistani mobile number into 03XXXXXXXXX format."""
    cleaned = value.strip().replace("-", "").replace(" ", "")
    if cleaned.startswith("+92"):
        cleaned = "0" + cleaned[3:]
    return cleaned


def mask_cnic(cnic: str) -> str:
    """Mask middle 7 digits of a test CNIC so full numbers are not exposed in responses."""
    parts = cnic.strip().split("-")
    if len(parts) == 3:
        return f"{parts[0]}-*******-{parts[2]}"
    return "*****-*******-*"


class UserProfileSerializer(serializers.ModelSerializer):
    """Safe user profile representation (never exposes password or OTP)."""

    class Meta:
        model = User
        fields = [
            "id",
            "username",
            "full_name",
            "email",
            "phone_number",
            "role",
            "cnic_test_masked",
            "district",
            "tehsil",
            "preferred_language",
            "phone_verified",
            "privacy_consent_accepted",
            "gps_consent_accepted",
            "is_active",
            "date_joined",
        ]
        read_only_fields = ["id", "username", "email", "role", "phone_verified", "is_active", "date_joined"]


class RegisterSerializer(serializers.Serializer):
    """Step 1 of 3: Citizen account registration."""

    full_name = serializers.CharField(max_length=160)
    email = serializers.EmailField()
    phone_number = serializers.CharField(max_length=20)
    password = serializers.CharField(write_only=True, min_length=8)
    confirm_password = serializers.CharField(write_only=True, min_length=8)

    def validate_email(self, value):
        email = value.strip().lower()
        if User.objects.filter(email__iexact=email).exists():
            raise serializers.ValidationError("An account with this email already exists.")
        return email

    def validate_phone_number(self, value):
        if not PHONE_REGEX.match(value.strip()):
            raise serializers.ValidationError("Enter a valid Pakistani mobile number (e.g., 0300-1234567).")
        normalized = normalize_phone(value)
        if User.objects.filter(phone_number=normalized).exists():
            raise serializers.ValidationError("An account with this mobile number already exists.")
        return normalized

    def validate(self, attrs):
        if attrs["password"] != attrs["confirm_password"]:
            raise serializers.ValidationError({"confirm_password": "Passwords do not match."})
        validate_password(attrs["password"])
        return attrs

    def create(self, validated_data):
        email = validated_data["email"]
        base_username = email.split("@")[0][:120]
        username = base_username
        counter = 1
        while User.objects.filter(username=username).exists():
            username = f"{base_username}{counter}"
            counter += 1

        return User.objects.create_user(
            username=username,
            email=email,
            password=validated_data["password"],
            full_name=validated_data["full_name"].strip(),
            phone_number=validated_data["phone_number"],
            role=User.Role.CITIZEN,
        )


class CnicTestSerializer(serializers.Serializer):
    """Step 2 of 3: Test-only CNIC, District, and Tehsil capture (no NADRA connection)."""

    cnic = serializers.CharField(max_length=20)
    district = serializers.CharField(max_length=80)
    tehsil = serializers.CharField(max_length=80)

    def validate_cnic(self, value):
        if not CNIC_REGEX.match(value.strip()):
            raise serializers.ValidationError("Use test CNIC format XXXXX-XXXXXXX-X (e.g., 35202-1234567-1).")
        return value.strip()


class OtpVerificationSerializer(serializers.Serializer):
    """Step 3 of 3: Demo 6-digit OTP verification (test code: 123456)."""

    otp_code = serializers.RegexField(regex=r"^\d{6}$", error_messages={"invalid": "Enter a 6-digit OTP code."})


class PrivacyConsentSerializer(serializers.Serializer):
    """Stores citizen consent for complaint processing and optional GPS permission."""

    privacy_consent_accepted = serializers.BooleanField()
    gps_consent_accepted = serializers.BooleanField(default=False)

    def validate_privacy_consent_accepted(self, value):
        if not value:
            raise serializers.ValidationError("You must accept the privacy notice to continue.")
        return value


class LoginSerializer(serializers.Serializer):
    """Authenticate using email, mobile number, or username + password."""

    identifier = serializers.CharField()
    password = serializers.CharField(write_only=True)

    def validate(self, attrs):
        identifier = attrs["identifier"].strip()
        password = attrs["password"]

        user_obj = (
            User.objects.filter(email__iexact=identifier).first()
            or User.objects.filter(phone_number=normalize_phone(identifier)).first()
            or User.objects.filter(username__iexact=identifier).first()
        )
        if not user_obj:
            raise serializers.ValidationError("Invalid credentials.")

        user = authenticate(username=user_obj.username, password=password)
        if not user:
            raise serializers.ValidationError("Invalid credentials.")
        if not user.is_active:
            raise serializers.ValidationError("This account is deactivated. Contact an administrator.")

        attrs["user"] = user
        return attrs


class ForgotPasswordSerializer(serializers.Serializer):
    """Simulated password reset using demo verification code (123456)."""

    identifier = serializers.CharField()
    verification_code = serializers.RegexField(regex=r"^\d{6}$")
    new_password = serializers.CharField(write_only=True, min_length=8)
    confirm_password = serializers.CharField(write_only=True, min_length=8)

    def validate(self, attrs):
        if attrs["new_password"] != attrs["confirm_password"]:
            raise serializers.ValidationError({"confirm_password": "Passwords do not match."})
        validate_password(attrs["new_password"])
        return attrs


class AdminUserManageSerializer(serializers.ModelSerializer):
    """Admin-only serializer for role assignment and activation status."""

    class Meta:
        model = User
        fields = [
            "id",
            "username",
            "full_name",
            "email",
            "phone_number",
            "role",
            "district",
            "tehsil",
            "phone_verified",
            "is_active",
            "date_joined",
        ]
        read_only_fields = ["id", "username", "email", "date_joined"]
