"""URL routes for /api/ai/."""

from django.urls import path

from .views import (
    AIReviewDecisionView,
    AIReviewListView,
    AssistantChatView,
    BudgetApprovalView,
    BudgetSuggestionListView,
    KnowledgeBaseFAQListCreateView,
)

urlpatterns = [
    path("reviews/", AIReviewListView.as_view(), name="ai-review-list"),
    path("reviews/<int:pk>/decide/", AIReviewDecisionView.as_view(), name="ai-review-decide"),
    path("budget-suggestions/", BudgetSuggestionListView.as_view(), name="ai-budget-list"),
    path("budget-suggestions/<int:pk>/approve/", BudgetApprovalView.as_view(), name="ai-budget-approve"),
    path("faqs/", KnowledgeBaseFAQListCreateView.as_view(), name="ai-faq-list"),
    path("assistant/chat/", AssistantChatView.as_view(), name="ai-assistant-chat"),
]
