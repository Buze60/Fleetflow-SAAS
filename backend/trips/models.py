from django.db import models
from django.conf import settings
import uuid


class Trip(models.Model):
    """Trip management model"""
    
    class Status(models.TextChoices):
        PENDING = 'pending', 'Pending'
        APPROVED = 'approved', 'Approved'
        IN_PROGRESS = 'in_progress', 'In Progress'
        COMPLETED = 'completed', 'Completed'
        CANCELLED = 'cancelled', 'Cancelled'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='trips')
    
    # Trip Details
    trip_number = models.CharField(max_length=50, unique=True)
    title = models.CharField(max_length=200, blank=True)
    purpose = models.CharField(max_length=200, blank=True)
    
    # Assignment
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='trips')
    driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='trips')
    
    # Route
    origin = models.CharField(max_length=300)
    origin_lat = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    origin_lng = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    destination = models.CharField(max_length=300)
    destination_lat = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    destination_lng = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    waypoints = models.JSONField(default=list, blank=True)
    
    # Schedule
    scheduled_start = models.DateTimeField()
    scheduled_end = models.DateTimeField(null=True, blank=True)
    actual_start = models.DateTimeField(null=True, blank=True)
    actual_end = models.DateTimeField(null=True, blank=True)
    
    # Distance & Fuel
    estimated_distance_km = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    actual_distance_km = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    estimated_fuel_liters = models.DecimalField(max_digits=8, decimal_places=2, default=0)
    actual_fuel_liters = models.DecimalField(max_digits=8, decimal_places=2, null=True, blank=True)
    
    # Status
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approved_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name='approved_trips')
    approved_at = models.DateTimeField(null=True, blank=True)
    cancellation_reason = models.TextField(blank=True)
    
    # Odometer
    start_odometer = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    end_odometer = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    
    # Passengers/Cargo
    passenger_count = models.IntegerField(default=0)
    cargo_description = models.TextField(blank=True)
    
    # Cost
    estimated_cost = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    actual_cost = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    
    # Notes
    notes = models.TextField(blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'trips'
        ordering = ['-scheduled_start']
    
    def __str__(self):
        return f"{self.trip_number} - {self.origin} to {self.destination}"


class TripUpdate(models.Model):
    """Trip progress updates"""
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    trip = models.ForeignKey(Trip, on_delete=models.CASCADE, related_name='updates')
    
    update_type = models.CharField(max_length=50)  # location, status, incident, note
    message = models.TextField(blank=True)
    lat = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    lng = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    odometer_reading = models.DecimalField(max_digits=10, decimal_places=2, null=True)
    photos = models.JSONField(default=list, blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'trip_updates'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.trip.trip_number} - {self.update_type}"
