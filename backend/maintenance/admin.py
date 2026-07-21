from django.contrib import admin
from .models import Garage, SparePart, MaintenanceRequest, MaintenanceRecord, ServiceReminder


@admin.register(Garage)
class GarageAdmin(admin.ModelAdmin):
    list_display = ['name', 'location', 'is_active']
    list_filter = ['is_active']


@admin.register(SparePart)
class SparePartAdmin(admin.ModelAdmin):
    list_display = ['part_number', 'name', 'quantity', 'minimum_quantity', 'unit_price']
    search_fields = ['part_number', 'name']


@admin.register(MaintenanceRequest)
class MaintenanceRequestAdmin(admin.ModelAdmin):
    list_display = ['request_number', 'vehicle', 'maintenance_type', 'priority', 'status', 'created_at']
    list_filter = ['status', 'priority', 'maintenance_type']
    search_fields = ['request_number', 'title']


@admin.register(MaintenanceRecord)
class MaintenanceRecordAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'total_cost', 'completed_at']
    list_filter = ['garage']


@admin.register(ServiceReminder)
class ServiceReminderAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'service_type', 'next_service_km', 'next_service_date', 'is_active']
    list_filter = ['is_active']
