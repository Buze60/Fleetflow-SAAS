from django.db import models
from django.conf import settings
import uuid


class FuelStation(models.Model):
    """Fuel station reference"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='fuel_stations')
    name = models.CharField(max_length=200)
    location = models.CharField(max_length=300)
    lat = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    lng = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    is_active = models.BooleanField(default=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'fuel_stations'
        ordering = ['name']
    
    def __str__(self):
        return self.name


class FuelRequest(models.Model):
    """Fuel request and approval model"""
    
    class Status(models.TextChoices):
        PENDING = 'pending', 'Pending'
        APPROVED = 'approved', 'Approved'
        REJECTED = 'rejected', 'Rejected'
        COMPLETED = 'completed', 'Completed'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='fuel_requests')
    
    # Request Details
    request_number = models.CharField(max_length=50, unique=True)
    driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='fuel_requests')
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='fuel_requests')
    trip = models.ForeignKey('trips.Trip', on_delete=models.SET_NULL, null=True, blank=True, related_name='fuel_requests')
    
    # Fuel Details
    fuel_station = models.ForeignKey(FuelStation, on_delete=models.SET_NULL, null=True, blank=True)
    fuel_type = models.CharField(max_length=20, default='diesel')
    requested_liters = models.DecimalField(max_digits=8, decimal_places=2)
    approved_liters = models.DecimalField(max_digits=8, decimal_places=2, null=True, blank=True)
    price_per_liter = models.DecimalField(max_digits=8, decimal_places=2, null=True, blank=True)
    total_amount = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    
    # Odometer
    odometer_reading = models.DecimalField(max_digits=10, decimal_places=2)
    
    # Receipt
    receipt_photo = models.ImageField(upload_to='fuel_receipts/', blank=True, null=True)
    receipt_number = models.CharField(max_length=100, blank=True)
    
    # Status
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approved_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name='approved_fuel_requests')
    approved_at = models.DateTimeField(null=True, blank=True)
    rejection_reason = models.TextField(blank=True)
    
    # Notes
    notes = models.TextField(blank=True)
    
    # Fraud Detection
    is_suspicious = models.BooleanField(default=False)
    suspicious_reason = models.CharField(max_length=200, blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'fuel_requests'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.request_number} - {self.driver.get_full_name()}"


class FuelRecord(models.Model):
    """Actual fueling records"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    fuel_request = models.OneToOneField(FuelRequest, on_delete=models.CASCADE, related_name='record')
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='fuel_records')
    driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='fuel_records')
    
    liters = models.DecimalField(max_digits=8, decimal_places=2)
    cost = models.DecimalField(max_digits=12, decimal_places=2)
    price_per_liter = models.DecimalField(max_digits=8, decimal_places=2)
    
    odometer_reading = models.DecimalField(max_digits=10, decimal_places=2)
    fuel_station = models.ForeignKey(FuelStation, on_delete=models.SET_NULL, null=True, blank=True)
    receipt_photo = models.ImageField(upload_to='fuel_receipts/', blank=True, null=True)
    
    filled_at = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'fuel_records'
        ordering = ['-filled_at']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.liters}L"
