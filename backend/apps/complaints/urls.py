"""URL routes for /api/complaints/."""

from django.urls import path

from .views import (
    AnalyticsSummaryView,
    ComplaintAttachmentCreateView,
    ComplaintDetailView,
    ComplaintDraftDetailView,
    ComplaintDraftListCreateView,
    ComplaintFeedbackCreateView,
    ComplaintListCreateView,
    ComplaintProgressNoteCreateView,
    ComplaintTrackView,
    FieldTaskDetailView,
    FieldTaskListCreateView,
    HotspotListView,
    MyComplaintsListView,
    SafetyReportsListView,
)

urlpatterns = [
    path("", ComplaintListCreateView.as_view(), name="complaint-list-create"),
    path("my/", MyComplaintsListView.as_view(), name="complaint-my-list"),
    path("safety-reports/", SafetyReportsListView.as_view(), name="complaint-safety-reports"),
    path("track/<str:reference>/", ComplaintTrackView.as_view(), name="complaint-track"),
    path("drafts/", ComplaintDraftListCreateView.as_view(), name="complaint-draft-list"),
    path("drafts/<int:pk>/", ComplaintDraftDetailView.as_view(), name="complaint-draft-detail"),
    path("tasks/", FieldTaskListCreateView.as_view(), name="field-task-list"),
    path("tasks/<int:pk>/", FieldTaskDetailView.as_view(), name="field-task-detail"),
    path("analytics/", AnalyticsSummaryView.as_view(), name="complaint-analytics"),
    path("hotspots/", HotspotListView.as_view(), name="complaint-hotspots"),
    path("<int:pk>/", ComplaintDetailView.as_view(), name="complaint-detail"),
    path("<int:pk>/progress-notes/", ComplaintProgressNoteCreateView.as_view(), name="complaint-add-note"),
    path("<int:pk>/attachments/", ComplaintAttachmentCreateView.as_view(), name="complaint-add-attachment"),
    path("<int:pk>/feedback/", ComplaintFeedbackCreateView.as_view(), name="complaint-add-feedback"),
]
