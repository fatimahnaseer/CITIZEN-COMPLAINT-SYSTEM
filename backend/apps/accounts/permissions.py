"""Reusable DRF permission classes enforcing role-based access control."""

from rest_framework.permissions import BasePermission


class IsAdminRole(BasePermission):
    """Allows access only to users with the `admin` role (or Django superusers)."""

    message = "Administrator privileges are required for this action."

    def has_permission(self, request, view):
        user = request.user
        return bool(user and user.is_authenticated and user.is_admin_role)


class IsStaffOrAdmin(BasePermission):
    """Allows department staff, safety officers, and admins (excludes citizens & field workers)."""

    message = "Authorized department or admin access is required."

    def has_permission(self, request, view):
        user = request.user
        return bool(user and user.is_authenticated and user.is_staff_member)


class IsSafetyAuthorized(BasePermission):
    """Restricts sensitive women's safety records to safety_officer and admin roles."""

    message = "Restricted access: only authorized Women Safety Officers or Admins may view this resource."

    def has_permission(self, request, view):
        user = request.user
        return bool(user and user.is_authenticated and user.can_view_private_safety)


class IsFieldWorkerOrStaff(BasePermission):
    """Allows field workers, department staff, safety officers, and admins."""

    def has_permission(self, request, view):
        user = request.user
        if not (user and user.is_authenticated):
            return False
        return user.is_staff_member or user.role == user.Role.FIELD_WORKER
