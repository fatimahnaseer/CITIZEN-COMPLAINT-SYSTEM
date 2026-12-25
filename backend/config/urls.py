"""Root URL configuration for Citizen Complaint System."""

from django.conf import settings
from django.conf.urls.static import static
from django.contrib import admin
from django.http import JsonResponse
from django.urls import include, path
from django.views.decorators.http import require_GET


@require_GET
def health(request):
    """Public health endpoint used by mobile/web clients to check backend connectivity."""
    return JsonResponse(
        {
            "status": "ok",
            "service": "Citizen Complaint System",
            "mode": "fyp_prototype",
            "ai_mode": settings.AI_MODE,
            "nadra_integration": "disabled_test_only",
            "govt_integrations": "simulated",
        }
    )


urlpatterns = [
    path("admin/", admin.site.urls),
    path("api/health/", health, name="api-health"),
    path("api/auth/", include("apps.accounts.urls")),
    path("api/departments/", include("apps.departments.urls")),
    path("api/providers/", include("apps.departments.provider_urls")),
    path("api/complaints/", include("apps.complaints.urls")),
    path("api/notifications/", include("apps.notifications.urls")),
    path("api/ai/", include("apps.ai_placeholders.urls")),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
