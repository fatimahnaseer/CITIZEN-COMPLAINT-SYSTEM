from django.contrib import admin

from .models import AIReviewSuggestion, BudgetSuggestion, KnowledgeBaseFAQ

admin.site.register(AIReviewSuggestion)
admin.site.register(BudgetSuggestion)
admin.site.register(KnowledgeBaseFAQ)
