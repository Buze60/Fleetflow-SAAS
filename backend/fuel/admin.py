from django.contrib import admin
from .models import FuelStation, FuelRequest, FuelRecord


@admin.register(FuelStation)
class FuelStationAdmin(admin.ModelAdmin):
    list_display = ['name', 'location', 'is_active']
    list_filter = ['is_active']


@admin.register(FuelRequest)
class FuelRequestAdmin(admin.ModelAdmin):
    list_display = ['request_number', 'driver', 'vehicle', 'requested_liters', 'status', 'created_at']
    list_filter = ['status']
    search_fields = ['request_number']


@admin.register(FuelRecord)
class FuelRecordAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'liters', 'cost', 'filled_at']
    list_filter = ['fuel_station']
