from django.contrib import admin

from .models import Department, DepartmentRoutingRule, RepairCostReference, ServiceProvider, Ward

admin.site.register(Ward)
admin.site.register(Department)
admin.site.register(DepartmentRoutingRule)
admin.site.register(ServiceProvider)
admin.site.register(RepairCostReference)
