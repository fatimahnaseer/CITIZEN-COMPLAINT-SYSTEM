"""Serializers for complaints, drafts, progress notes, field tasks, and feedback."""

from rest_framework import serializers

from .models import (
    Complaint,
    ComplaintAttachment,
    ComplaintDraft,
    ComplaintFeedback,
    FieldTask,
    ProgressNote,
)


class ComplaintAttachmentSerializer(serializers.ModelSerializer):
    class Meta:
        model = ComplaintAttachment
        fields = [
            "id",
            "file_name",
            "file_url",
            "image",
            "mime_type",
            "size_bytes",
            "is_after_work_photo",
            "uploaded_at",
        ]
        read_only_fields = ["id", "uploaded_at"]

    def validate(self, attrs):
        mime = attrs.get("mime_type", "image/jpeg")
        size = attrs.get("size_bytes", 0)
        if mime not in {"image/jpeg", "image/jpg", "image/png"}:
            raise serializers.ValidationError({"mime_type": "Only JPG or PNG images are supported."})
        if size > 10 * 1024 * 1024:
            raise serializers.ValidationError({"size_bytes": "Maximum photo size is 10 MB."})
        return attrs


class ProgressNoteSerializer(serializers.ModelSerializer):
    author_name = serializers.SerializerMethodField()

    class Meta:
        model = ProgressNote
        fields = ["id", "complaint", "author", "author_name", "note", "status_snapshot", "is_internal", "created_at"]
        read_only_fields = ["id", "complaint", "author", "author_name", "status_snapshot", "created_at"]

    def get_author_name(self, obj):
        return obj.author.full_name or obj.author.username


class ComplaintFeedbackSerializer(serializers.ModelSerializer):
    class Meta:
        model = ComplaintFeedback
        fields = ["id", "complaint", "is_resolved_confirmed", "rating", "comments", "reopen_requested", "created_at"]
        read_only_fields = ["id", "complaint", "created_at"]

    def validate_rating(self, value):
        if not 1 <= value <= 5:
            raise serializers.ValidationError("Rating must be between 1 and 5.")
        return value


class ComplaintSerializer(serializers.ModelSerializer):
    citizen_name = serializers.SerializerMethodField()
    department_name = serializers.CharField(source="department.name", read_only=True)
    ward_name = serializers.CharField(source="ward.name", read_only=True)
    category_display = serializers.CharField(source="get_category_display", read_only=True)
    status_display = serializers.CharField(source="get_status_display", read_only=True)
    attachments = ComplaintAttachmentSerializer(many=True, read_only=True)
    progress_notes = serializers.SerializerMethodField()

    class Meta:
        model = Complaint
        fields = [
            "id",
            "reference",
            "citizen",
            "citizen_name",
            "category",
            "category_display",
            "title",
            "description",
            "address",
            "latitude",
            "longitude",
            "ward",
            "ward_name",
            "department",
            "department_name",
            "assigned_team",
            "status",
            "status_display",
            "priority",
            "is_private",
            "false_report_acknowledged",
            "noticed_at",
            "attachments",
            "progress_notes",
            "created_at",
            "updated_at",
        ]
        read_only_fields = ["id", "reference", "citizen", "created_at", "updated_at"]

    def get_citizen_name(self, obj):
        if obj.is_private:
            request = self.context.get("request")
            # Mask citizen identity on restricted reports unless viewer is owner or safety authorized
            if not request or (request.user != obj.citizen and not request.user.can_view_private_safety):
                return "Restricted"
        return obj.citizen.full_name or obj.citizen.username

    def get_progress_notes(self, obj):
        request = self.context.get("request")
        notes = obj.progress_notes.all()
        if not request or not request.user.is_staff_member:
            notes = notes.filter(is_internal=False)
        return ProgressNoteSerializer(notes, many=True).data

    def validate(self, attrs):
        if self.instance is None and not attrs.get("false_report_acknowledged", False):
            raise serializers.ValidationError(
                {"false_report_acknowledged": "Please acknowledge the false-report notice before submitting."}
            )
        return attrs


class ComplaintDraftSerializer(serializers.ModelSerializer):
    class Meta:
        model = ComplaintDraft
        fields = ["id", "category", "title", "description", "address", "latitude", "longitude", "updated_at"]
        read_only_fields = ["id", "updated_at"]


class FieldTaskSerializer(serializers.ModelSerializer):
    complaint_reference = serializers.CharField(source="complaint.reference", read_only=True)
    complaint_title = serializers.CharField(source="complaint.title", read_only=True)
    complaint_address = serializers.CharField(source="complaint.address", read_only=True)
    worker_name = serializers.SerializerMethodField()

    class Meta:
        model = FieldTask
        fields = [
            "id",
            "complaint",
            "complaint_reference",
            "complaint_title",
            "complaint_address",
            "assigned_worker",
            "worker_name",
            "task_title",
            "status",
            "worker_notes",
            "updated_at",
        ]

    def get_worker_name(self, obj):
        if not obj.assigned_worker:
            return "Unassigned"
        return obj.assigned_worker.full_name or obj.assigned_worker.username
