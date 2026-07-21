from django.db import models
from django.conf import settings
import uuid


class GPSTracking(models.Model):
    """GPS tracking data"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='gps_tracks')
    driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True)
    trip = models.ForeignKey('trips.Trip', on_delete=models.SET_NULL, null=True, blank=True)
    
    # Location
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)
    altitude = models.DecimalField(max_digits=8, decimal_places=2, null=True)
    
    # Movement
    speed = models.DecimalField(max_digits=6, decimal_places=2, default=0)  # km/h
    heading = models.DecimalField(max_digits=5, decimal_places=2, null=True)  # degrees
    odometer = models.DecimalField(max_digits=10, decimal_places=2, null=True)
    
    # Status
    ignition_on = models.BooleanField(default=True)
    moving = models.BooleanField(default=False)
    
    # Metadata
    battery_level = models.IntegerField(null=True)
    signal_strength = models.IntegerField(null=True)
    
    recorded_at = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'gps_tracking'
        ordering = ['-recorded_at']
        indexes = [
            models.Index(fields=['vehicle', 'recorded_at']),
            models.Index(fields=['recorded_at']),
        ]
    
    def __str__(self):
        return f"{self.vehicle.plate_number} at {self.recorded_at}"


class Geofence(models.Model):
    """Geofence zones"""
    
    class Shape(models.TextChoices):
        CIRCLE = 'circle', 'Circle'
        POLYGON = 'polygon', 'Polygon'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='geofences')
    name = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    
    # Geofence definition
    shape = models.CharField(max_length=10, choices=Shape.choices, default=Shape.CIRCLE)
    center_lat = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    center_lng = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    radius_meters = models.IntegerField(default=1000)
    polygon_points = models.JSONField(default=list, blank=True)
    
    # Rules
    vehicles = models.ManyToManyField('vehicles.Vehicle', blank=True, related_name='geofences')
    
    # Alerts
    alert_on_enter = models.BooleanField(default=True)
    alert_on_exit = models.BooleanField(default=True)
    alert_on_speed_violation = models.BooleanField(default=False)
    speed_limit_kmh = models.IntegerField(null=True, blank=True)
    
    # Schedule
    is_active = models.BooleanField(default=True)
    active_hours_start = models.TimeField(null=True, blank=True)
    active_hours_end = models.TimeField(null=True, blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'geofences'
        ordering = ['name']
    
    def __str__(self):
        return self.name


class GeofenceAlert(models.Model):
    """Geofence violation alerts"""
    
    class AlertType(models.TextChoices):
        ENTER = 'enter', 'Enter'
        EXIT = 'exit', 'Exit'
        SPEED_VIOLATION = 'speed_violation', 'Speed Violation'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    geofence = models.ForeignKey(Geofence, on_delete=models.CASCADE, related_name='alerts')
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='geofence_alerts')
    driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True)
    
    alert_type = models.CharField(max_length=20, choices=AlertType.choices)
    message = models.TextField()
    
    # Location at alert
    latitude = models.DecimalField(max_digits=9, decimal_places=6)
    longitude = models.DecimalField(max_digits=9, decimal_places=6)
    speed = models.DecimalField(max_digits=6, decimal_places=2, null=True)
    
    acknowledged = models.BooleanField(default=False)
    acknowledged_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name='acknowledged_alerts')
    acknowledged_at = models.DateTimeField(null=True, blank=True)
    
    triggered_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'geofence_alerts'
        ordering = ['-triggered_at']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.alert_type}"
