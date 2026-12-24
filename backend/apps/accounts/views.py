"""Authentication, onboarding, profile, and admin user-management views."""

from django.conf import settings
from django.db.models import Q
from rest_framework import generics, status
from rest_framework.authtoken.models import Token
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.notifications.services import log_audit_event

from .models import User
from .permissions import IsAdminRole
from .serializers import (
    AdminUserManageSerializer,
    CnicTestSerializer,
    ForgotPasswordSerializer,
    LoginSerializer,
    OtpVerificationSerializer,
    PrivacyConsentSerializer,
    RegisterSerializer,
    UserProfileSerializer,
    mask_cnic,
    normalize_phone,
)


class RegisterView(APIView):
    """POST /api/auth/register/ — Create a new citizen account and issue an API token."""

    permission_classes = [AllowAny]

    def post(self, request):
        serializer = RegisterSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = serializer.save()
        token, _ = Token.objects.get_or_create(user=user)
        log_audit_event(
            actor=user,
            action="user_registered",
            target_type="User",
            target_id=str(user.id),
            detail=f"New citizen registered: {user.email}",
            request=request,
        )
        return Response(
            {
                "token": token.key,
                "user": UserProfileSerializer(user).data,
                "demo_note": "Proceed to Step 2 (test CNIC) and Step 3 (demo OTP 123456).",
            },
            status=status.HTTP_201_CREATED,
        )


class CnicTestStepView(APIView):
    """POST /api/auth/cnic/ — Save test-only CNIC, district, and tehsil (no NADRA API)."""

    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = CnicTestSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = request.user
        user.cnic_test_masked = mask_cnic(serializer.validated_data["cnic"])
        user.district = serializer.validated_data["district"].strip()
        user.tehsil = serializer.validated_data["tehsil"].strip()
        user.save(update_fields=["cnic_test_masked", "district", "tehsil"])

        return Response(
            {
                "message": "Test CNIC details saved (no live NADRA verification).",
                "user": UserProfileSerializer(user).data,
            }
        )


class VerifyOtpView(APIView):
    """POST /api/auth/verify-otp/ — Verify 6-digit demo OTP (123456)."""

    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = OtpVerificationSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        code = serializer.validated_data["otp_code"]

        if not settings.ALLOW_DEMO_OTP or code != settings.DEMO_OTP_CODE:
            return Response(
                {"detail": "Invalid OTP code. Use demo OTP 123456 in prototype mode."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        user = request.user
        user.phone_verified = True
        user.save(update_fields=["phone_verified"])
        return Response({"message": "Phone verified (demo mode).", "user": UserProfileSerializer(user).data})


class PrivacyConsentView(APIView):
    """POST /api/auth/consent/ — Save citizen privacy and GPS consent."""

    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = PrivacyConsentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        user = request.user
        user.privacy_consent_accepted = serializer.validated_data["privacy_consent_accepted"]
        user.gps_consent_accepted = serializer.validated_data["gps_consent_accepted"]
        user.save(update_fields=["privacy_consent_accepted", "gps_consent_accepted"])
        return Response({"message": "Consent preferences updated.", "user": UserProfileSerializer(user).data})


class LoginView(APIView):
    """POST /api/auth/login/ — Authenticate and return DRF Token + user profile."""

    permission_classes = [AllowAny]

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        if not serializer.is_valid():
            log_audit_event(
                actor=None,
                action="sign_in_failed",
                target_type="Auth",
                target_id=str(request.data.get("identifier", ""))[:80],
                detail="Failed sign-in attempt (credentials not logged).",
                request=request,
            )
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        user = serializer.validated_data["user"]
        token, _ = Token.objects.get_or_create(user=user)
        log_audit_event(
            actor=user,
            action="sign_in_success",
            target_type="User",
            target_id=str(user.id),
            detail=f"User signed in with role={user.role}",
            request=request,
        )
        return Response({"token": token.key, "user": UserProfileSerializer(user).data})


class LogoutView(APIView):
    """POST /api/auth/logout/ — Revoke current API token."""

    permission_classes = [IsAuthenticated]

    def post(self, request):
        Token.objects.filter(user=request.user).delete()
        return Response({"message": "Signed out successfully."})


class ForgotPasswordView(APIView):
    """POST /api/auth/forgot-password/ — Simulated password reset flow."""

    permission_classes = [AllowAny]

    def post(self, request):
        serializer = ForgotPasswordSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)

        if serializer.validated_data["verification_code"] != settings.DEMO_OTP_CODE:
            return Response(
                {"detail": "Invalid verification code. Use demo code 123456."},
                status=status.HTTP_400_BAD_REQUEST,
            )

        identifier = serializer.validated_data["identifier"].strip()
        user = (
            User.objects.filter(email__iexact=identifier).first()
            or User.objects.filter(phone_number=normalize_phone(identifier)).first()
        )
        if not user:
            return Response({"detail": "No matching account found."}, status=status.HTTP_404_NOT_FOUND)

        user.set_password(serializer.validated_data["new_password"])
        user.save()
        Token.objects.filter(user=user).delete()
        log_audit_event(
            actor=user,
            action="password_reset_demo",
            target_type="User",
            target_id=str(user.id),
            detail="Password reset completed via prototype flow (new password not logged).",
            request=request,
        )
        return Response({"message": "Password reset successfully. Please sign in with your new password."})


class ProfileView(generics.RetrieveUpdateAPIView):
    """GET/PATCH /api/auth/profile/ — View or update the signed-in user's profile."""

    serializer_class = UserProfileSerializer
    permission_classes = [IsAuthenticated]

    def get_object(self):
        return self.request.user


class AdminUserListView(generics.ListAPIView):
    """GET /api/auth/users/ — Admin user search & listing."""

    serializer_class = AdminUserManageSerializer
    permission_classes = [IsAdminRole]

    def get_queryset(self):
        qs = User.objects.all().order_by("-date_joined")
        search = self.request.query_params.get("search", "").strip()
        role = self.request.query_params.get("role", "").strip()
        if search:
            qs = qs.filter(
                Q(full_name__icontains=search)
                | Q(email__icontains=search)
                | Q(phone_number__icontains=search)
                | Q(username__icontains=search)
            )
        if role:
            qs = qs.filter(role=role)
        return qs


class AdminUserDetailView(generics.RetrieveUpdateAPIView):
    """GET/PATCH /api/auth/users/<id>/ — Admin role assignment & account activation."""

    queryset = User.objects.all()
    serializer_class = AdminUserManageSerializer
    permission_classes = [IsAdminRole]

    def perform_update(self, serializer):
        previous_role = serializer.instance.role
        previous_active = serializer.instance.is_active
        user = serializer.save()
        log_audit_event(
            actor=self.request.user,
            action="user_role_or_status_updated",
            target_type="User",
            target_id=str(user.id),
            detail=f"role: {previous_role} -> {user.role}; active: {previous_active} -> {user.is_active}",
            request=self.request,
        )
