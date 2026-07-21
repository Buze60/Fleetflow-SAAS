from django.contrib import admin
from .models import GPSTracking, Geofence, GeofenceAlert


@admin.register(GPSTracking)
class GPSTrackingAdmin(admin.ModelAdmin):
    list_display = ['vehicle', 'latitude', 'longitude', 'speed', 'recorded_at']
    list_filter = ['vehicle', 'moving']
    date_hierarchy = 'recorded_at'


@admin.register(Geofence)
class GeofenceAdmin(admin.ModelAdmin):
    list_display = ['name', 'shape', 'radius_meters', 'is_active']
    list_filter = ['shape', 'is_active']


@admin.register(GeofenceAlert)
class GeofenceAlertAdmin(admin.ModelAdmin):
    list_display = ['geofence', 'vehicle', 'alert_type', 'triggered_at', 'acknowledged']
    list_filter = ['alert_type', 'acknowledged']
