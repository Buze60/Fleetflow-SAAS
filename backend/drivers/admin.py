from django.contrib import admin
from .models import Driver, DriverDocument, DriverViolation


@admin.register(Driver)
class DriverAdmin(admin.ModelAdmin):
    list_display = ['user', 'license_number', 'license_expiry', 'employment_status', 'company']
    list_filter = ['employment_status', 'company']
    search_fields = ['user__first_name', 'user__last_name', 'license_number']


@admin.register(DriverDocument)
class DriverDocumentAdmin(admin.ModelAdmin):
    list_display = ['driver', 'document_type', 'title', 'expiry_date']
    list_filter = ['document_type']


@admin.register(DriverViolation)
class DriverViolationAdmin(admin.ModelAdmin):
    list_display = ['driver', 'violation_type', 'severity', 'occurred_at']
    list_filter = ['violation_type', 'severity']
