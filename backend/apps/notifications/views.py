"""Views for user notifications and restricted admin security audit logs."""

from rest_framework import generics, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import IsSafetyAuthorized

from .models import AuditLog, Notification
from .serializers import AuditLogSerializer, NotificationSerializer


class MyNotificationListView(generics.ListAPIView):
    """GET /api/notifications/ — List notifications belonging to the signed-in user."""

    serializer_class = NotificationSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return Notification.objects.filter(recipient=self.request.user).select_related("complaint")


class MarkNotificationReadView(APIView):
    """POST /api/notifications/<id>/mark-read/ — Toggle or mark notification as read."""

    permission_classes = [IsAuthenticated]

    def post(self, request, pk):
        notif = Notification.objects.filter(pk=pk, recipient=request.user).first()
        if not notif:
            return Response({"detail": "Notification not found."}, status=status.HTTP_404_NOT_FOUND)
        is_read = request.data.get("is_read", True)
        notif.is_read = bool(is_read)
        notif.save(update_fields=["is_read"])
        return Response(NotificationSerializer(notif).data)


class AuditLogListView(generics.ListAPIView):
    """GET /api/notifications/audit-logs/ — Security & status audit trail (Admin / Safety Officer)."""

    serializer_class = AuditLogSerializer
    permission_classes = [IsSafetyAuthorized]

    def get_queryset(self):
        qs = AuditLog.objects.select_related("actor").all()
        action = self.request.query_params.get("action", "").strip()
        if action:
            qs = qs.filter(action__icontains=action)
        return qs
