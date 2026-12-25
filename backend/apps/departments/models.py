"""
Models for Punjab Wards, Simulated Government Departments, Housing Societies,
Routing Rules, Sample Service Providers, and Repair Cost References.
"""

from django.db import models


class Ward(models.Model):
    """Sample Punjab municipal ward or housing society boundary metadata."""

    AREA_TYPES = [
        ("municipal_ward", "Municipal Ward"),
        ("housing_society", "Housing Society"),
        ("tehsil_zone", "Tehsil Zone"),
    ]

    code = models.CharField(max_length=32, unique=True)
    name = models.CharField(max_length=120)
    city = models.CharField(max_length=80, default="Lahore")
    district = models.CharField(max_length=80, default="Lahore")
    area_type = models.CharField(max_length=30, choices=AREA_TYPES, default="municipal_ward")
    center_lat = models.DecimalField(max_digits=10, decimal_places=7, null=True, blank=True)
    center_lng = models.DecimalField(max_digits=10, decimal_places=7, null=True, blank=True)
    is_simulated = models.BooleanField(default=True)

    class Meta:
        ordering = ["city", "code"]

    def __str__(self):
        return f"{self.code} - {self.name}"


class Department(models.Model):
    """Simulated government department or private housing society office."""

    ORG_TYPES = [
        ("government_department", "Government Department"),
        ("housing_society", "Housing Society"),
    ]

    name = models.CharField(max_length=160, unique=True)
    organization_type = models.CharField(max_length=30, choices=ORG_TYPES, default="government_department")
    coverage_area = models.CharField(max_length=180, blank=True)
    contact_email = models.EmailField(blank=True)
    is_simulated = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["name"]

    def __str__(self):
        return self.name


class DepartmentRoutingRule(models.Model):
    """Category + Ward routing rule (simulated routing, no live govt API)."""

    category = models.CharField(max_length=32)
    ward = models.ForeignKey(Ward, on_delete=models.SET_NULL, null=True, blank=True, related_name="routing_rules")
    department = models.ForeignKey(Department, on_delete=models.CASCADE, related_name="routing_rules")
    default_team_name = models.CharField(max_length=120, default="Maintenance Team A")
    priority_weight = models.IntegerField(default=1)
    is_active = models.BooleanField(default=True)

    class Meta:
        ordering = ["category", "-priority_weight"]

    def __str__(self):
        ward_label = self.ward.code if self.ward else "All Wards"
        return f"{self.category} @ {ward_label} -> {self.department.name}"


class ServiceProvider(models.Model):
    """Sample service provider directory entry for repair budget & contractor suggestions."""

    name = models.CharField(max_length=160)
    service_category = models.CharField(max_length=100)
    coverage_area = models.CharField(max_length=180, blank=True)
    contact_phone = models.CharField(max_length=30, blank=True)
    rating = models.DecimalField(max_digits=3, decimal_places=2, default=4.20)
    is_sample_data = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-rating", "name"]

    def __str__(self):
        return f"{self.name} ({self.service_category})"


class RepairCostReference(models.Model):
    """Sample PKR unit repair cost dataset for advisory budget estimates."""

    SEVERITY_LEVELS = [("low", "Low"), ("medium", "Medium"), ("high", "High")]

    category = models.CharField(max_length=32)
    severity = models.CharField(max_length=20, choices=SEVERITY_LEVELS, default="medium")
    unit_description = models.CharField(max_length=120)
    min_cost_pkr = models.PositiveIntegerField()
    max_cost_pkr = models.PositiveIntegerField()
    source_label = models.CharField(max_length=160, default="Sample municipal estimate")
    updated_at = models.DateTimeField(auto_now=True)

    class Meta:
        ordering = ["category", "severity"]

    def __str__(self):
        return f"{self.category} ({self.severity}): PKR {self.min_cost_pkr}-{self.max_cost_pkr}"
