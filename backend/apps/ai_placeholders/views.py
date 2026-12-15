"""Views for AI placeholder reviews, budget approvals, bilingual KB, and chatbot."""

from django.utils import timezone
from rest_framework import generics, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import IsStaffOrAdmin
from apps.notifications.services import log_audit_event

from .models import AIReviewSuggestion, BudgetSuggestion, KnowledgeBaseFAQ
from .serializers import (
    AIReviewSuggestionSerializer,
    AssistantChatSerializer,
    BudgetSuggestionSerializer,
    KnowledgeBaseFAQSerializer,
)
from .services import generate_civic_assistant_reply


class AIReviewListView(generics.ListAPIView):
    """GET /api/ai/reviews/ — Staff/Admin queue of advisory AI suggestions (non-private only)."""

    serializer_class = AIReviewSuggestionSerializer
    permission_classes = [IsStaffOrAdmin]

    def get_queryset(self):
        return AIReviewSuggestion.objects.filter(complaint__is_private=False).select_related("complaint")


class AIReviewDecisionView(APIView):
    """POST /api/ai/reviews/<id>/decide/ — Confirm or override advisory AI category."""

    permission_classes = [IsStaffOrAdmin]

    def post(self, request, pk):
        suggestion = AIReviewSuggestion.objects.filter(pk=pk, complaint__is_private=False).select_related("complaint").first()
        if not suggestion:
            return Response({"detail": "AI suggestion not found."}, status=status.HTTP_404_NOT_FOUND)

        decision = request.data.get("human_decision")
        if decision not in {"confirmed", "overridden"}:
            return Response({"detail": "human_decision must be 'confirmed' or 'overridden'."}, status=status.HTTP_400_BAD_REQUEST)

        corrected_category = request.data.get("corrected_category")
        if decision == "overridden" and corrected_category:
            suggestion.complaint.category = corrected_category
            suggestion.complaint.save(update_fields=["category"])

        suggestion.human_decision = decision
        suggestion.reviewed_by = request.user
        suggestion.reviewed_at = timezone.now()
        suggestion.save(update_fields=["human_decision", "reviewed_by", "reviewed_at"])

        log_audit_event(
            actor=request.user,
            action=f"ai_suggestion_{decision}",
            target_type="Complaint",
            target_id=suggestion.complaint.reference,
            detail=f"Human reviewer set AI decision={decision}",
            request=request,
        )
        return Response(AIReviewSuggestionSerializer(suggestion).data)


class BudgetSuggestionListView(generics.ListAPIView):
    """GET /api/ai/budget-suggestions/ — Advisory PKR repair budgets & suggested providers."""

    serializer_class = BudgetSuggestionSerializer
    permission_classes = [IsStaffOrAdmin]

    def get_queryset(self):
        return BudgetSuggestion.objects.filter(complaint__is_private=False).select_related(
            "complaint", "suggested_provider"
        )


class BudgetApprovalView(APIView):
    """POST /api/ai/budget-suggestions/<id>/approve/ — Human approval of advisory budget."""

    permission_classes = [IsStaffOrAdmin]

    def post(self, request, pk):
        budget = BudgetSuggestion.objects.filter(pk=pk, complaint__is_private=False).select_related("complaint").first()
        if not budget:
            return Response({"detail": "Budget suggestion not found."}, status=status.HTTP_404_NOT_FOUND)

        approval_status = request.data.get("approval_status", "approved")
        if approval_status not in {"approved", "rejected"}:
            return Response({"detail": "approval_status must be 'approved' or 'rejected'."}, status=status.HTTP_400_BAD_REQUEST)

        budget.approval_status = approval_status
        budget.approved_by = request.user
        budget.approved_at = timezone.now()
        budget.save(update_fields=["approval_status", "approved_by", "approved_at"])

        log_audit_event(
            actor=request.user,
            action=f"budget_{approval_status}",
            target_type="Complaint",
            target_id=budget.complaint.reference,
            detail=f"Advisory budget {approval_status}: PKR {budget.estimated_min_pkr}-{budget.estimated_max_pkr}",
            request=request,
        )
        return Response(BudgetSuggestionSerializer(budget).data)


class KnowledgeBaseFAQListCreateView(generics.ListCreateAPIView):
    """GET/POST /api/ai/faqs/ — List FAQs (all authenticated) or add FAQ (staff/admin)."""

    serializer_class = KnowledgeBaseFAQSerializer

    def get_permissions(self):
        if self.request.method in ("GET", "HEAD", "OPTIONS"):
            return [IsAuthenticated()]
        return [IsStaffOrAdmin()]

    def get_queryset(self):
        qs = KnowledgeBaseFAQ.objects.all()
        lang = self.request.query_params.get("language", "").strip()
        if lang in {"en", "ur"}:
            qs = qs.filter(language=lang)
        return qs


class AssistantChatView(APIView):
    """POST /api/ai/assistant/chat/ — Bilingual mock AI Civic Assistant."""

    permission_classes = [IsAuthenticated]

    def post(self, request):
        serializer = AssistantChatSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        result = generate_civic_assistant_reply(
            user=request.user,
            message=serializer.validated_data["message"],
            language=serializer.validated_data["language"],
        )
        return Response(result)
