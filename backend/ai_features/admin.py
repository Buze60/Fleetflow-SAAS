from django.contrib import admin
from .models import AIInsight, AIReport, AIChatLog


@admin.register(AIInsight)
class AIInsightAdmin(admin.ModelAdmin):
    list_display = ['title', 'insight_type', 'severity', 'confidence_score', 'is_read', 'generated_at']
    list_filter = ['insight_type', 'severity', 'is_read']
    search_fields = ['title', 'description']


@admin.register(AIReport)
class AIReportAdmin(admin.ModelAdmin):
    list_display = ['title', 'report_type', 'date_from', 'date_to', 'generated_at']
    list_filter = ['report_type']
    date_hierarchy = 'generated_at'


@admin.register(AIChatLog)
class AIChatLogAdmin(admin.ModelAdmin):
    list_display = ['user', 'query', 'created_at']
    search_fields = ['query', 'response']
