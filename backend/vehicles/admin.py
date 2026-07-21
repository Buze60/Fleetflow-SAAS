from django.contrib import admin
from .models import Vehicle, VehicleDocument, VehicleInspection, VehicleHistory


@admin.register(Vehicle)
class VehicleAdmin(admin.ModelAdmin):
    list_display = ['plate_number', 'make', 'model', 'year', 'status', 'company']
    list_filter = ['status', 'fuel_type', 'category', 'company']
    search_fields = ['plate_number', 'make', 'model', 'vin']


@admin.register(VehicleDocument)
class VehicleDocumentAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'document_type', 'title', 'expiry_date']
    list_filter = ['document_type']


@admin.register(VehicleInspection)
class VehicleInspectionAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'inspection_type', 'result', 'inspected_at']
    list_filter = ['inspection_type', 'result']


@admin.register(VehicleHistory)
class VehicleHistoryAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'action', 'performed_by', 'timestamp']
    list_filter = ['action']
