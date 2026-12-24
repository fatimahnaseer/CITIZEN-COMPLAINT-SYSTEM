"""URL routes for /api/departments/."""

from django.urls import path

from .views import (
    DepartmentDetailView,
    DepartmentListCreateView,
    RoutingRuleListCreateView,
    WardDetailView,
    WardListCreateView,
)

urlpatterns = [
    path("", DepartmentListCreateView.as_view(), name="department-list"),
    path("<int:pk>/", DepartmentDetailView.as_view(), name="department-detail"),
    path("wards/", WardListCreateView.as_view(), name="ward-list"),
    path("wards/<int:pk>/", WardDetailView.as_view(), name="ward-detail"),
    path("routing-rules/", RoutingRuleListCreateView.as_view(), name="routing-rule-list"),
]
