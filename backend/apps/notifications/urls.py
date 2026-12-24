"""URL routes for /api/notifications/."""

from django.urls import path

from .views import AuditLogListView, MarkNotificationReadView, MyNotificationListView

urlpatterns = [
    path("", MyNotificationListView.as_view(), name="notification-list"),
    path("<int:pk>/mark-read/", MarkNotificationReadView.as_view(), name="notification-mark-read"),
    path("audit-logs/", AuditLogListView.as_view(), name="audit-log-list"),
]
