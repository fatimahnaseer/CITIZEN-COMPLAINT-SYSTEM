"""Models for advisory AI review suggestions, PKR budget estimates, and bilingual FAQs."""

from django.conf import settings
from django.db import models


class AIReviewSuggestion(models.Model):
    """Advisory AI classification, severity, and duplicate-detection placeholder."""

    DECISIONS = [
        ("pending", "Pending Human Review"),
        ("confirmed", "Confirmed by Staff"),
        ("overridden", "Overridden by Staff"),
    ]

    complaint = models.OneToOneField(
        "complaints.Complaint",
        on_delete=models.CASCADE,
        related_name="ai_review",
    )
    predicted_category = models.CharField(max_length=32)
    confidence_label = models.CharField(max_length=40, default="0.86 (Mock Placeholder)")
    severity_estimate = models.CharField(max_length=20, default="medium")
    priority_suggestion = models.CharField(max_length=20, default="high")
    contributing_factors = models.TextField(blank=True)
    possible_duplicate_ref = models.CharField(max_length=32, blank=True)
    human_decision = models.CharField(max_length=20, choices=DECISIONS, default="pending")
    reviewed_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="reviewed_ai_suggestions",
    )
    reviewed_at = models.DateTimeField(null=True, blank=True)

    def __str__(self):
        return f"AIReview({self.complaint.reference}): {self.predicted_category} [{self.human_decision}]"


class BudgetSuggestion(models.Model):
    """Advisory PKR repair budget and contractor suggestion requiring human approval."""

    APPROVAL_STATUSES = [
        ("pending", "Pending Approval"),
        ("approved", "Approved"),
        ("rejected", "Rejected"),
    ]

    complaint = models.OneToOneField(
        "complaints.Complaint",
        on_delete=models.CASCADE,
        related_name="budget_suggestion",
    )
    estimated_min_pkr = models.PositiveIntegerField(default=0)
    estimated_max_pkr = models.PositiveIntegerField(default=0)
    estimate_factors = models.TextField(blank=True)
    suggested_provider = models.ForeignKey(
        "departments.ServiceProvider",
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="budget_suggestions",
    )
    approval_status = models.CharField(max_length=20, choices=APPROVAL_STATUSES, default="pending")
    approved_by = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="approved_budgets",
    )
    approved_at = models.DateTimeField(null=True, blank=True)

    def __str__(self):
        return f"Budget({self.complaint.reference}): PKR {self.estimated_min_pkr}-{self.estimated_max_pkr}"


class KnowledgeBaseFAQ(models.Model):
    """Bilingual (English / Urdu) FAQ entries used by the placeholder AI Civic Assistant."""

    LANGUAGES = [("en", "English"), ("ur", "Urdu")]

    language = models.CharField(max_length=5, choices=LANGUAGES, default="en")
    question = models.CharField(max_length=255)
    answer = models.TextField()
    topic = models.CharField(max_length=60, default="general")
    is_active = models.BooleanField(default=True)
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["language", "topic", "id"]

    def __str__(self):
        return f"[{self.language}] {self.question}"
