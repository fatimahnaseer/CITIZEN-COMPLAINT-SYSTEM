"""URL routes for /api/providers/."""

from django.urls import path

from .views import (
    RepairCostListCreateView,
    ServiceProviderDetailView,
    ServiceProviderListCreateView,
)

urlpatterns = [
    path("", ServiceProviderListCreateView.as_view(), name="provider-list"),
    path("<int:pk>/", ServiceProviderDetailView.as_view(), name="provider-detail"),
    path("repair-costs/", RepairCostListCreateView.as_view(), name="repair-cost-list"),
]
