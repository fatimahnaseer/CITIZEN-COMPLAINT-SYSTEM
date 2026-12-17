"""
Placeholder AI heuristics (NO real TensorFlow, OpenCV, or LLM models yet).

Future Sprint Note:
Replace these deterministic heuristics with trained classification/vision/LLM
services while keeping the returned payload structure identical so mobile and
admin clients continue working seamlessly.
"""

from apps.departments.models import RepairCostReference, ServiceProvider

from .models import AIReviewSuggestion, BudgetSuggestion, KnowledgeBaseFAQ

KEYWORD_SEVERITY_HIGH = ("urgent", "deep", "blocked", "overflow", "live wire", "danger", "accident")


def create_placeholder_suggestions_for_complaint(complaint):
    """Generate advisory AI triage & budget placeholders for non-private complaints."""
    if complaint.is_private:
        # Sensitive women's safety reports stay excluded from general AI duplicate/budget queues.
        return None

    text_blob = f"{complaint.title} {complaint.description}".lower()
    severity = "high" if any(k in text_blob for k in KEYWORD_SEVERITY_HIGH) else "medium"
    priority = "high" if severity == "high" else "medium"

    # Look for a recent non-private complaint in the same category/ward as a simple duplicate hint.
    from apps.complaints.models import Complaint

    candidate = (
        Complaint.objects.filter(
            is_private=False,
            category=complaint.category,
        )
        .exclude(pk=complaint.pk)
        .order_by("-created_at")
        .first()
    )

    ai_review, _ = AIReviewSuggestion.objects.get_or_create(
        complaint=complaint,
        defaults={
            "predicted_category": complaint.category,
            "confidence_label": "0.87 (Mock Placeholder)",
            "severity_estimate": severity,
            "priority_suggestion": priority,
            "contributing_factors": (
                f"Advisory placeholder based on category '{complaint.category}' and text keywords. "
                "Human review required before action."
            ),
            "possible_duplicate_ref": candidate.reference if candidate else "",
        },
    )

    cost_ref = (
        RepairCostReference.objects.filter(category=complaint.category, severity=severity).first()
        or RepairCostReference.objects.filter(category=complaint.category).first()
    )
    min_pkr = cost_ref.min_cost_pkr if cost_ref else 10000
    max_pkr = cost_ref.max_cost_pkr if cost_ref else 25000

    provider = ServiceProvider.objects.filter(service_category__icontains=complaint.category[:5]).first()
    if not provider:
        provider = ServiceProvider.objects.first()

    BudgetSuggestion.objects.get_or_create(
        complaint=complaint,
        defaults={
            "estimated_min_pkr": min_pkr,
            "estimated_max_pkr": max_pkr,
            "estimate_factors": (
                f"Advisory PKR range from sample cost dataset (category={complaint.category}, "
                f"severity={severity}). Requires authorized approval."
            ),
            "suggested_provider": provider,
        },
    )
    return ai_review


def generate_civic_assistant_reply(*, user, message: str, language: str = "en") -> dict:
    """
    Placeholder bilingual AI Civic Assistant.
    Guardrail: Strictly shows ONLY the signed-in citizen's non-private complaints
    and never reveals women's safety report details.
    """
    lang = "ur" if language == "ur" else "en"
    lower_msg = message.lower().strip()

    # Privacy guardrail for women's safety / restricted queries
    if any(word in lower_msg for word in ("women", "safety", "harassment", "private", "خواتین", "تحفظ")):
        reply = (
            "خواتین کے تحفظ کی رپورٹس خفیہ رکھی جاتی ہیں اور عوامی چیٹ بوٹ میں ظاہر نہیں کی جاتیں۔ براہ کرم ایپ میں 'Private Women Safety Report' اسکرین استعمال کریں۔"
            if lang == "ur"
            else "Women's safety reports are strictly confidential and never disclosed through the AI assistant. Please use the dedicated Private Women Safety Report screen in the app."
        )
        return {"reply": reply, "language": lang, "is_ai_placeholder": True, "privacy_filtered": True}

    # Status check for the signed-in citizen's own non-private complaints
    if any(word in lower_msg for word in ("status", "my complaint", "track", "progress", "اسٹیٹس", "شکایت", "صورتحال")):
        from apps.complaints.models import Complaint

        latest = (
            Complaint.objects.filter(citizen=user, is_private=False)
            .order_by("-created_at")
            .first()
        )
        if latest:
            reply = (
                f"آپ کی تازہ ترین شکایت {latest.reference} ({latest.title}) کا اسٹیٹس اس وقت '{latest.get_status_display()}' ہے۔"
                if lang == "ur"
                else f"Your latest non-private complaint {latest.reference} ({latest.title}) is currently '{latest.get_status_display()}'."
            )
        else:
            reply = (
                "آپ کے اکاؤنٹ میں کوئی عوامی شکایت موجود نہیں ہے۔ نئی شکایت درج کرنے کے لیے ہوم اسکرین استعمال کریں۔"
                if lang == "ur"
                else "You have no general complaints recorded yet. Tap 'Report a Civic Issue' on Citizen Home to submit one."
            )
        return {"reply": reply, "language": lang, "is_ai_placeholder": True, "privacy_filtered": False}

    # FAQ match
    faqs = KnowledgeBaseFAQ.objects.filter(language=lang, is_active=True)
    for faq in faqs:
        words = [w for w in faq.question.lower().split() if len(w) > 3]
        if any(w in lower_msg for w in words):
            return {"reply": faq.answer, "language": lang, "is_ai_placeholder": True, "matched_faq_id": faq.id}

    default_reply = (
        "یہ ایک ابتدائی AI معاون (Placeholder) ہے۔ آپ اپنی شکایت کا اسٹیٹس پوچھ سکتے ہیں یا شکایت درج کرنے کا طریقہ معلوم کر سکتے ہیں۔"
        if lang == "ur"
        else "This is an advisory AI Civic Assistant placeholder. You can ask 'How can I submit a complaint?' or 'Check my complaint status'."
    )
    return {"reply": default_reply, "language": lang, "is_ai_placeholder": True}
