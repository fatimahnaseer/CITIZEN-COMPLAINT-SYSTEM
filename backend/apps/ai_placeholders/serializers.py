"""Serializers for advisory AI reviews, budget suggestions, and bilingual FAQs."""

from rest_framework import serializers

from .models import AIReviewSuggestion, BudgetSuggestion, KnowledgeBaseFAQ


class AIReviewSuggestionSerializer(serializers.ModelSerializer):
    complaint_reference = serializers.CharField(source="complaint.reference", read_only=True)
    complaint_title = serializers.CharField(source="complaint.title", read_only=True)
    actual_category = serializers.CharField(source="complaint.category", read_only=True)

    class Meta:
        model = AIReviewSuggestion
        fields = [
            "id",
            "complaint",
            "complaint_reference",
            "complaint_title",
            "actual_category",
            "predicted_category",
            "confidence_label",
            "severity_estimate",
            "priority_suggestion",
            "contributing_factors",
            "possible_duplicate_ref",
            "human_decision",
            "reviewed_by",
            "reviewed_at",
        ]


class BudgetSuggestionSerializer(serializers.ModelSerializer):
    complaint_reference = serializers.CharField(source="complaint.reference", read_only=True)
    complaint_title = serializers.CharField(source="complaint.title", read_only=True)
    provider_name = serializers.CharField(source="suggested_provider.name", read_only=True)

    class Meta:
        model = BudgetSuggestion
        fields = [
            "id",
            "complaint",
            "complaint_reference",
            "complaint_title",
            "estimated_min_pkr",
            "estimated_max_pkr",
            "estimate_factors",
            "suggested_provider",
            "provider_name",
            "approval_status",
            "approved_by",
            "approved_at",
        ]


class KnowledgeBaseFAQSerializer(serializers.ModelSerializer):
    class Meta:
        model = KnowledgeBaseFAQ
        fields = "__all__"


class AssistantChatSerializer(serializers.Serializer):
    message = serializers.CharField(max_length=500)
    language = serializers.ChoiceField(choices=["en", "ur"], default="en")
