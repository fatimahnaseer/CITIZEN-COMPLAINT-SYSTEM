"""
PostgreSQL/Django models for Complaints, Attachments, Drafts, Progress Notes,
Field Worker Tasks, and Citizen Feedback / Reopen Requests.
"""

import uuid

from django.conf import settings
from django.db import models
from django.utils import timezone


class Complaint(models.Model):
    """Core civic complaint record linked to citizen, ward, and simulated department."""

    CATEGORIES = [
        ("pothole", "Road / pothole"),
        ("garbage", "Garbage"),
        ("sewage", "Sewage overflow"),
        ("water", "Water leakage"),
        ("streetlight", "Streetlight"),
        ("electricity", "Electricity"),
        ("gas", "Gas supply"),
        ("womens_safety", "Women safety"),
        ("parking", "Parking"),
    ]

    STATUSES = [
        ("submitted", "Submitted"),
        ("review", "Under review"),
        ("assigned", "Assigned"),
        ("progress", "Work in progress"),
        ("resolved", "Resolved"),
        ("reopened", "Reopened"),
    ]

    PRIORITIES = [
        ("low", "Low"),
        ("medium", "Medium"),
        ("high", "High"),
        ("urgent", "Urgent"),
    ]

    citizen = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.PROTECT,
        related_name="complaints",
    )
    reference = models.CharField(max_length=32, unique=True, blank=True, db_index=True)
    category = models.CharField(max_length=32, choices=CATEGORIES, db_index=True)
    title = models.CharField(max_length=180)
    description = models.TextField()
    address = models.CharField(max_length=300, blank=True)
    latitude = models.DecimalField(max_digits=10, decimal_places=7, null=True, blank=True)
    longitude = models.DecimalField(max_digits=10, decimal_places=7, null=True, blank=True)

    ward = models.ForeignKey(
        "departments.Ward",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="complaints",
    )
    department = models.ForeignKey(
        "departments.Department",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="complaints",
    )
    assigned_team = models.CharField(max_length=120, blank=True)

    status = models.CharField(max_length=20, choices=STATUSES, default="submitted", db_index=True)
    priority = models.CharField(max_length=20, choices=PRIORITIES, default="medium")
    is_private = models.BooleanField(default=False, db_index=True)
    false_report_acknowledged = models.BooleanField(default=False)
    noticed_at = models.DateTimeField(null=True, blank=True)
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-created_at"]

    def save(self, *args, **kwargs):
        if not self.reference:
            year = timezone.now().year
            short_hex = uuid.uuid4().hex[:5].upper()
            self.reference = f"CCS-{year}-{short_hex}"
        if self.category == "womens_safety":
            # Mandatory privacy enforcement for women's safety reports
            self.is_private = True
        super().save(*args, **kwargs)

    def __str__(self):
        return f"{self.reference} ({self.category})"


class ComplaintAttachment(models.Model):
    """Photo evidence attached to a complaint or after-work completion."""

    complaint = models.ForeignKey(Complaint, on_delete=models.CASCADE, related_name="attachments")
    image = models.ImageField(upload_to="complaint_photos/%Y/%m/", null=True, blank=True)
    file_name = models.CharField(max_length=255)
    file_url = models.CharField(max_length=500, blank=True)
    mime_type = models.CharField(max_length=50, default="image/jpeg")
    size_bytes = models.PositiveIntegerField(default=0)
    is_after_work_photo = models.BooleanField(default=False)
    uploaded_at = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.complaint.reference}: {self.file_name}"


class ComplaintDraft(models.Model):
    """Citizen saved draft for completing a report later."""

    citizen = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name="complaint_drafts",
    )
    category = models.CharField(max_length=32, choices=Complaint.CATEGORIES, default="pothole")
    title = models.CharField(max_length=180, blank=True)
    description = models.TextField(blank=True)
    address = models.CharField(max_length=300, blank=True)
    latitude = models.DecimalField(max_digits=10, decimal_places=7, null=True, blank=True)
    longitude = models.DecimalField(max_digits=10, decimal_places=7, null=True, blank=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-updated_at"]

    def __str__(self):
        return f"Draft({self.citizen_id}): {self.title or self.category}"


class ProgressNote(models.Model):
    """Timeline progress note (internal staff note or citizen-visible update)."""

    complaint = models.ForeignKey(Complaint, on_delete=models.CASCADE, related_name="progress_notes")
    author = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="authored_notes")
    note = models.TextField()
    status_snapshot = models.CharField(max_length=20, blank=True)
    is_internal = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["created_at"]

    def __str__(self):
        return f"Note({self.complaint.reference}) by {self.author_id}"


class FieldTask(models.Model):
    """Maintenance task assigned to a field worker."""

    TASK_STATUSES = [
        ("open", "Open"),
        ("in_progress", "In Progress"),
        ("completed", "Completed"),
    ]

    complaint = models.ForeignKey(Complaint, on_delete=models.CASCADE, related_name="field_tasks")
    assigned_worker = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="assigned_tasks",
    )
    task_title = models.CharField(max_length=180)
    status = models.CharField(max_length=20, choices=TASK_STATUSES, default="open")
    worker_notes = models.TextField(blank=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["-updated_at"]

    def __str__(self):
        return f"Task({self.complaint.reference}): {self.status}"


class ComplaintFeedback(models.Model):
    """Citizen satisfaction feedback and optional reopen request."""

    complaint = models.ForeignKey(Complaint, on_delete=models.CASCADE, related_name="feedback_entries")
    citizen = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT)
    is_resolved_confirmed = models.BooleanField(default=True)
    rating = models.PositiveSmallIntegerField(default=5)
    comments = models.TextField(blank=True)
    reopen_requested = models.BooleanField(default=False)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-created_at"]
