"""URL routes for authentication and user management."""

from django.urls import path

from .views import (
    AdminUserDetailView,
    AdminUserListView,
    CnicTestStepView,
    ForgotPasswordView,
    LoginView,
    LogoutView,
    PrivacyConsentView,
    ProfileView,
    RegisterView,
    VerifyOtpView,
)

urlpatterns = [
    path("register/", RegisterView.as_view(), name="auth-register"),
    path("cnic/", CnicTestStepView.as_view(), name="auth-cnic-test"),
    path("verify-otp/", VerifyOtpView.as_view(), name="auth-verify-otp"),
    path("consent/", PrivacyConsentView.as_view(), name="auth-consent"),
    path("login/", LoginView.as_view(), name="auth-login"),
    path("logout/", LogoutView.as_view(), name="auth-logout"),
    path("forgot-password/", ForgotPasswordView.as_view(), name="auth-forgot-password"),
    path("profile/", ProfileView.as_view(), name="auth-profile"),
    path("users/", AdminUserListView.as_view(), name="admin-user-list"),
    path("users/<int:pk>/", AdminUserDetailView.as_view(), name="admin-user-detail"),
]
