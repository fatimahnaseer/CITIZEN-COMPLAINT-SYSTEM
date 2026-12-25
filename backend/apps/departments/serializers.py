"""Serializers for wards, departments, routing rules, providers, and repair costs."""

from rest_framework import serializers

from .models import Department, DepartmentRoutingRule, RepairCostReference, ServiceProvider, Ward


class WardSerializer(serializers.ModelSerializer):
    class Meta:
        model = Ward
        fields = "__all__"


class DepartmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = Department
        fields = "__all__"


class DepartmentRoutingRuleSerializer(serializers.ModelSerializer):
    department_name = serializers.CharField(source="department.name", read_only=True)
    ward_name = serializers.CharField(source="ward.name", read_only=True)

    class Meta:
        model = DepartmentRoutingRule
        fields = "__all__"


class ServiceProviderSerializer(serializers.ModelSerializer):
    class Meta:
        model = ServiceProvider
        fields = "__all__"


class RepairCostReferenceSerializer(serializers.ModelSerializer):
    class Meta:
        model = RepairCostReference
        fields = "__all__"

    def validate(self, attrs):
        min_cost = attrs.get("min_cost_pkr", getattr(self.instance, "min_cost_pkr", 0))
        max_cost = attrs.get("max_cost_pkr", getattr(self.instance, "max_cost_pkr", 0))
        if max_cost < min_cost:
            raise serializers.ValidationError({"max_cost_pkr": "Maximum cost must be >= minimum cost."})
        return attrs
