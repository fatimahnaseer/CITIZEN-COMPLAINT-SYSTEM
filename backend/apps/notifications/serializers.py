"""Serializers for notifications and audit logs."""

from rest_framework import serializers

from .models import AuditLog, Notification


class NotificationSerializer(serializers.ModelSerializer):
    complaint_reference = serializers.CharField(source="complaint.reference", read_only=True)

    class Meta:
        model = Notification
        fields = [
            "id",
            "complaint",
            "complaint_reference",
            "title",
            "message",
            "is_read",
            "created_at",
        ]
        read_only_fields = ["id", "complaint", "complaint_reference", "title", "message", "created_at"]


class AuditLogSerializer(serializers.ModelSerializer):
    actor_name = serializers.SerializerMethodField()

    class Meta:
        model = AuditLog
        fields = [
            "id",
            "actor",
            "actor_name",
            "action",
            "target_type",
            "target_id",
            "detail",
            "ip_address",
            "created_at",
        ]

    def get_actor_name(self, obj):
        if not obj.actor:
            return "Anonymous / System"
        return obj.actor.full_name or obj.actor.username
