"""Views for complaint submission, tracking, drafts, field tasks, analytics, and safety isolation."""

from django.db.models import Count, Q
from django.shortcuts import get_object_or_404
from rest_framework import generics, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.accounts.permissions import IsFieldWorkerOrStaff, IsSafetyAuthorized, IsStaffOrAdmin
from apps.ai_placeholders.services import create_placeholder_suggestions_for_complaint
from apps.departments.models import DepartmentRoutingRule
from apps.notifications.services import create_notification, log_audit_event

from .models import Complaint, ComplaintAttachment, ComplaintDraft, ComplaintFeedback, FieldTask, ProgressNote
from .serializers import (
    ComplaintAttachmentSerializer,
    ComplaintDraftSerializer,
    ComplaintFeedbackSerializer,
    ComplaintSerializer,
    FieldTaskSerializer,
    ProgressNoteSerializer,
)


def _auto_route_complaint(complaint: Complaint):
    """Apply simulated DepartmentRoutingRule matching category + optional ward."""
    rule = (
        DepartmentRoutingRule.objects.filter(
            is_active=True,
            category=complaint.category,
            ward=complaint.ward,
        ).first()
        or DepartmentRoutingRule.objects.filter(
            is_active=True,
            category=complaint.category,
            ward__isnull=True,
        ).first()
    )
    if rule:
        complaint.department = rule.department
        complaint.assigned_team = rule.default_team_name
        complaint.save(update_fields=["department", "assigned_team"])


def _can_access_complaint(user, complaint: Complaint) -> bool:
    """Centralized access check enforcing private women's safety isolation."""
    if complaint.is_private:
        return complaint.citizen_id == user.id or user.can_view_private_safety
    return complaint.citizen_id == user.id or user.is_staff_member


class ComplaintListCreateView(generics.ListCreateAPIView):
    """
    GET  /api/complaints/ — Staff/Admin general complaint queue (is_private=False enforced).
    POST /api/complaints/ — Authenticated citizen submits a new complaint.
    """

    serializer_class = ComplaintSerializer

    def get_permissions(self):
        if self.request.method == "POST":
            return [IsAuthenticated()]
        return [IsStaffOrAdmin()]

    def get_queryset(self):
        # Strictly exclude private women's safety reports from the general queue
        qs = (
            Complaint.objects.filter(is_private=False)
            .select_related("citizen", "department", "ward")
            .prefetch_related("attachments", "progress_notes")
        )
        category = self.request.query_params.get("category", "").strip()
        status_filter = self.request.query_params.get("status", "").strip()
        ward_id = self.request.query_params.get("ward", "").strip()
        search = self.request.query_params.get("search", "").strip()

        if category:
            qs = qs.filter(category=category)
        if status_filter:
            qs = qs.filter(status=status_filter)
        if ward_id:
            qs = qs.filter(ward_id=ward_id)
        if search:
            qs = qs.filter(
                Q(reference__icontains=search)
                | Q(title__icontains=search)
                | Q(address__icontains=search)
                | Q(description__icontains=search)
            )
        return qs

    def perform_create(self, serializer):
        complaint = serializer.save(citizen=self.request.user)
        _auto_route_complaint(complaint)
        ProgressNote.objects.create(
            complaint=complaint,
            author=self.request.user,
            note="Complaint submitted and queued for initial verification.",
            status_snapshot=complaint.status,
            is_internal=False,
        )
        create_placeholder_suggestions_for_complaint(complaint)
        create_notification(
            recipient=self.request.user,
            complaint=complaint,
            title=f"Complaint {complaint.reference} submitted",
            message="Your report has been registered. Track progress anytime in My Complaints.",
        )
        log_audit_event(
            actor=self.request.user,
            action="complaint_submitted",
            target_type="Complaint",
            target_id=complaint.reference,
            detail=f"Category={complaint.category}; is_private={complaint.is_private}",
            request=self.request,
        )


class MyComplaintsListView(generics.ListAPIView):
    """GET /api/complaints/my/ — List only complaints submitted by the signed-in citizen."""

    serializer_class = ComplaintSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return (
            Complaint.objects.filter(citizen=self.request.user)
            .select_related("department", "ward")
            .prefetch_related("attachments", "progress_notes")
        )


class SafetyReportsListView(generics.ListAPIView):
    """GET /api/complaints/safety-reports/ — Restricted women's safety queue."""

    serializer_class = ComplaintSerializer
    permission_classes = [IsSafetyAuthorized]

    def get_queryset(self):
        log_audit_event(
            actor=self.request.user,
            action="safety_queue_accessed",
            target_type="SafetyReports",
            detail="Authorized personnel accessed restricted women's safety report list.",
            request=self.request,
        )
        return (
            Complaint.objects.filter(is_private=True)
            .select_related("citizen", "department", "ward")
            .prefetch_related("attachments", "progress_notes")
        )


class ComplaintDetailView(generics.RetrieveUpdateAPIView):
    """GET/PATCH /api/complaints/<id>/ — Retrieve or update complaint with privacy enforcement."""

    queryset = Complaint.objects.select_related("citizen", "department", "ward").prefetch_related(
        "attachments", "progress_notes"
    )
    serializer_class = ComplaintSerializer
    permission_classes = [IsAuthenticated]

    def get_object(self):
        complaint = super().get_object()
        if not _can_access_complaint(self.request.user, complaint):
            self.permission_denied(self.request, message="You do not have permission to access this complaint.")
        if self.request.method in ("PATCH", "PUT") and not self.request.user.is_staff_member:
            self.permission_denied(self.request, message="Only authorized staff may update complaint status.")
        return complaint

    def perform_update(self, serializer):
        old_status = serializer.instance.status
        complaint = serializer.save()
        if old_status != complaint.status:
            create_notification(
                recipient=complaint.citizen,
                complaint=complaint,
                title=f"{complaint.reference} updated to {complaint.get_status_display()}",
                message=f"Your complaint status changed from {old_status} to {complaint.status}.",
            )
        log_audit_event(
            actor=self.request.user,
            action="complaint_updated",
            target_type="Complaint",
            target_id=complaint.reference,
            detail=f"status={complaint.status}, dept={complaint.department_id}",
            request=self.request,
        )


class ComplaintTrackView(APIView):
    """GET /api/complaints/track/<reference>/ — Track complaint by reference number."""

    permission_classes = [IsAuthenticated]

    def get(self, request, reference):
        complaint = get_object_or_404(
            Complaint.objects.select_related("citizen", "department", "ward").prefetch_related(
                "attachments", "progress_notes"
            ),
            reference__iexact=reference.strip(),
        )
        if not _can_access_complaint(request.user, complaint):
            return Response({"detail": "Not authorized to view this complaint."}, status=status.HTTP_403_FORBIDDEN)
        return Response(ComplaintSerializer(complaint, context={"request": request}).data)


class ComplaintProgressNoteCreateView(APIView):
    """POST /api/complaints/<id>/progress-notes/ — Add progress note & optional citizen notification."""

    permission_classes = [IsStaffOrAdmin]

    def post(self, request, pk):
        complaint = get_object_or_404(Complaint, pk=pk)
        if complaint.is_private and not request.user.can_view_private_safety:
            return Response({"detail": "Restricted women's safety record."}, status=status.HTTP_403_FORBIDDEN)

        serializer = ProgressNoteSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        note = serializer.save(
            complaint=complaint,
            author=request.user,
            status_snapshot=complaint.status,
        )

        notify_citizen = bool(request.data.get("notify_citizen", True)) and not note.is_internal
        if notify_citizen:
            create_notification(
                recipient=complaint.citizen,
                complaint=complaint,
                title=f"Update on {complaint.reference}",
                message=note.note,
            )

        log_audit_event(
            actor=request.user,
            action="progress_note_added",
            target_type="Complaint",
            target_id=complaint.reference,
            detail=f"is_internal={note.is_internal}",
            request=request,
        )
        return Response(ProgressNoteSerializer(note).data, status=status.HTTP_201_CREATED)


class ComplaintAttachmentCreateView(APIView):
    """POST /api/complaints/<id>/attachments/ — Attach evidence or after-work photo."""

    permission_classes = [IsAuthenticated]

    def post(self, request, pk):
        complaint = get_object_or_404(Complaint, pk=pk)
        if not _can_access_complaint(request.user, complaint):
            return Response({"detail": "Permission denied."}, status=status.HTTP_403_FORBIDDEN)

        serializer = ComplaintAttachmentSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        attachment = serializer.save(complaint=complaint)
        return Response(ComplaintAttachmentSerializer(attachment).data, status=status.HTTP_201_CREATED)


class ComplaintFeedbackCreateView(APIView):
    """POST /api/complaints/<id>/feedback/ — Citizen feedback and optional reopen request."""

    permission_classes = [IsAuthenticated]

    def post(self, request, pk):
        complaint = get_object_or_404(Complaint, pk=pk, citizen=request.user)
        serializer = ComplaintFeedbackSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        feedback = serializer.save(complaint=complaint, citizen=request.user)

        if feedback.reopen_requested:
            complaint.status = "reopened"
            complaint.save(update_fields=["status"])
            ProgressNote.objects.create(
                complaint=complaint,
                author=request.user,
                note=f"Citizen requested reopening: {feedback.comments or 'Issue not fully resolved.'}",
                status_snapshot="reopened",
                is_internal=False,
            )

        return Response(ComplaintFeedbackSerializer(feedback).data, status=status.HTTP_201_CREATED)


class ComplaintDraftListCreateView(generics.ListCreateAPIView):
    """GET/POST /api/complaints/drafts/ — Citizen saved drafts."""

    serializer_class = ComplaintDraftSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return ComplaintDraft.objects.filter(citizen=self.request.user)

    def perform_create(self, serializer):
        serializer.save(citizen=self.request.user)


class ComplaintDraftDetailView(generics.RetrieveUpdateDestroyAPIView):
    """GET/PATCH/DELETE /api/complaints/drafts/<id>/ — Manage an individual draft."""

    serializer_class = ComplaintDraftSerializer
    permission_classes = [IsAuthenticated]

    def get_queryset(self):
        return ComplaintDraft.objects.filter(citizen=self.request.user)


class FieldTaskListCreateView(generics.ListCreateAPIView):
    """GET/POST /api/complaints/tasks/ — Field worker task board (excludes private reports)."""

    serializer_class = FieldTaskSerializer
    permission_classes = [IsFieldWorkerOrStaff]

    def get_queryset(self):
        qs = FieldTask.objects.filter(complaint__is_private=False).select_related("complaint", "assigned_worker")
        if self.request.user.role == self.request.user.Role.FIELD_WORKER:
            qs = qs.filter(Q(assigned_worker=self.request.user) | Q(assigned_worker__isnull=True))
        return qs


class FieldTaskDetailView(generics.RetrieveUpdateAPIView):
    """GET/PATCH /api/complaints/tasks/<id>/ — Update field task progress."""

    serializer_class = FieldTaskSerializer
    permission_classes = [IsFieldWorkerOrStaff]

    def get_queryset(self):
        return FieldTask.objects.filter(complaint__is_private=False).select_related("complaint", "assigned_worker")

    def perform_update(self, serializer):
        task = serializer.save()
        if task.status == "in_progress":
            task.complaint.status = "progress"
            task.complaint.save(update_fields=["status"])
        elif task.status == "completed":
            task.complaint.status = "resolved"
            task.complaint.save(update_fields=["status"])
            create_notification(
                recipient=task.complaint.citizen,
                complaint=task.complaint,
                title=f"{task.complaint.reference} marked resolved",
                message="Field team completed the repair. Please confirm resolution or send feedback.",
            )


class AnalyticsSummaryView(APIView):
    """GET /api/complaints/analytics/ — Aggregated operational KPIs (excludes is_private)."""

    permission_classes = [IsStaffOrAdmin]

    def get(self, request):
        base_qs = Complaint.objects.filter(is_private=False)
        status_counts = dict(base_qs.values_list("status").annotate(total=Count("id")))
        category_counts = list(
            base_qs.values("category").annotate(total=Count("id")).order_by("-total")
        )
        ward_counts = list(
            base_qs.values("ward__name").annotate(total=Count("id")).order_by("-total")
        )
        return Response(
            {
                "total_complaints": base_qs.count(),
                "under_review": status_counts.get("review", 0) + status_counts.get("submitted", 0),
                "in_progress": status_counts.get("assigned", 0) + status_counts.get("progress", 0),
                "resolved": status_counts.get("resolved", 0),
                "reopened": status_counts.get("reopened", 0),
                "by_category": category_counts,
                "by_ward": ward_counts,
                "note": "Restricted women's safety reports are excluded from general analytics.",
            }
        )


class HotspotListView(APIView):
    """GET /api/complaints/hotspots/ — Recurring area counts for maintenance planning."""

    permission_classes = [IsStaffOrAdmin]

    def get(self, request):
        base_qs = Complaint.objects.filter(is_private=False)
        category = request.query_params.get("category", "").strip()
        if category:
            base_qs = base_qs.filter(category=category)

        hotspots = list(
            base_qs.values("ward__code", "ward__name", "category")
            .annotate(complaint_count=Count("id"))
            .order_by("-complaint_count")[:20]
        )
        return Response({"hotspots": hotspots, "privacy_note": "Excludes restricted safety reports."})
