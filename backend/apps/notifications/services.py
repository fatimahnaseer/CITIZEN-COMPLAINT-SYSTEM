"""Helper service functions for creating notifications and audit events."""

from .models import AuditLog, Notification


def get_client_ip(request) -> str:
    """Extract client IP safely for audit logging."""
    if not request:
        return ""
    forwarded = request.META.get("HTTP_X_FORWARDED_FOR")
    if forwarded:
        return forwarded.split(",")[0].strip()[:45]
    return (request.META.get("REMOTE_ADDR") or "")[:45]


def log_audit_event(*, actor, action: str, target_type: str, target_id: str = "", detail: str = "", request=None):
    """Persist an audit log entry without recording sensitive credentials."""
    return AuditLog.objects.create(
        actor=actor if (actor and getattr(actor, "is_authenticated", False)) else None,
        action=action,
        target_type=target_type,
        target_id=target_id,
        detail=detail,
        ip_address=get_client_ip(request),
    )


def create_notification(*, recipient, title: str, message: str, complaint=None):
    """Create a notification record for a citizen or staff user."""
    return Notification.objects.create(
        recipient=recipient,
        complaint=complaint,
        title=title,
        message=message,
    )
