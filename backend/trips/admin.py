from django.contrib import admin
from .models import Trip, TripUpdate


@admin.register(Trip)
class TripAdmin(admin.ModelAdmin):
    list_display = ['trip_number', 'vehicle', 'driver', 'origin', 'destination', 'status', 'scheduled_start']
    list_filter = ['status']
    search_fields = ['trip_number', 'origin', 'destination']


@admin.register(TripUpdate)
class TripUpdateAdmin(admin.ModelAdmin):
    list_display = ['trip', 'update_type', 'message', 'created_at']
    list_filter = ['update_type']
