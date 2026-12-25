"""Views for wards, departments, routing rules, service providers, and repair costs."""

from rest_framework import generics
from rest_framework.permissions import IsAuthenticated

from apps.accounts.permissions import IsStaffOrAdmin

from .models import Department, DepartmentRoutingRule, RepairCostReference, ServiceProvider, Ward
from .serializers import (
    DepartmentRoutingRuleSerializer,
    DepartmentSerializer,
    RepairCostReferenceSerializer,
    ServiceProviderSerializer,
    WardSerializer,
)


class StaffWriteAuthenticatedReadMixin:
    """Allow authenticated reads (for dropdowns/tracking) while restricting writes to staff/admin."""

    def get_permissions(self):
        if self.request.method in ("GET", "HEAD", "OPTIONS"):
            return [IsAuthenticated()]
        return [IsStaffOrAdmin()]


class WardListCreateView(StaffWriteAuthenticatedReadMixin, generics.ListCreateAPIView):
    queryset = Ward.objects.all()
    serializer_class = WardSerializer


class WardDetailView(StaffWriteAuthenticatedReadMixin, generics.RetrieveUpdateDestroyAPIView):
    queryset = Ward.objects.all()
    serializer_class = WardSerializer


class DepartmentListCreateView(StaffWriteAuthenticatedReadMixin, generics.ListCreateAPIView):
    queryset = Department.objects.all()
    serializer_class = DepartmentSerializer


class DepartmentDetailView(StaffWriteAuthenticatedReadMixin, generics.RetrieveUpdateDestroyAPIView):
    queryset = Department.objects.all()
    serializer_class = DepartmentSerializer


class RoutingRuleListCreateView(generics.ListCreateAPIView):
    queryset = DepartmentRoutingRule.objects.select_related("department", "ward").all()
    serializer_class = DepartmentRoutingRuleSerializer
    permission_classes = [IsStaffOrAdmin]


class ServiceProviderListCreateView(generics.ListCreateAPIView):
    serializer_class = ServiceProviderSerializer
    permission_classes = [IsStaffOrAdmin]

    def get_queryset(self):
        qs = ServiceProvider.objects.all()
        category = self.request.query_params.get("category", "").strip()
        if category:
            qs = qs.filter(service_category__icontains=category)
        return qs


class ServiceProviderDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = ServiceProvider.objects.all()
    serializer_class = ServiceProviderSerializer
    permission_classes = [IsStaffOrAdmin]


class RepairCostListCreateView(generics.ListCreateAPIView):
    queryset = RepairCostReference.objects.all()
    serializer_class = RepairCostReferenceSerializer
    permission_classes = [IsStaffOrAdmin]
