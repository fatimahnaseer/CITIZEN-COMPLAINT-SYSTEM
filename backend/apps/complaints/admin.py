from django.contrib import admin

from .models import (
    Complaint,
    ComplaintAttachment,
    ComplaintDraft,
    ComplaintFeedback,
    FieldTask,
    ProgressNote,
)

admin.site.register(Complaint)
admin.site.register(ComplaintAttachment)
admin.site.register(ComplaintDraft)
admin.site.register(ProgressNote)
admin.site.register(FieldTask)
admin.site.register(ComplaintFeedback)
