from django.db import models
from django.conf import settings
import uuid


class Vehicle(models.Model):
    """Vehicle management model"""
    
    class Status(models.TextChoices):
        ACTIVE = 'active', 'Active'
        INACTIVE = 'inactive', 'Inactive'
        MAINTENANCE = 'maintenance', 'In Maintenance'
        RETIRED = 'retired', 'Retired'
    
    class FuelType(models.TextChoices):
        DIESEL = 'diesel', 'Diesel'
        GASOLINE = 'gasoline', 'Gasoline'
        ELECTRIC = 'electric', 'Electric'
        HYBRID = 'hybrid', 'Hybrid'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='vehicles')
    
    # Vehicle Information
    plate_number = models.CharField(max_length=20)
    vin = models.CharField(max_length=17, blank=True, verbose_name='Vehicle Identification Number')
    engine_number = models.CharField(max_length=50, blank=True)
    make = models.CharField(max_length=100)
    model = models.CharField(max_length=100)
    year = models.IntegerField()
    color = models.CharField(max_length=50, blank=True)
    
    # Classification
    category = models.CharField(max_length=50, blank=True)
    fuel_type = models.CharField(max_length=20, choices=FuelType.choices, default=FuelType.DIESEL)
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    
    # Specifications
    capacity = models.IntegerField(help_text='Passenger capacity', default=5)
    payload_capacity_kg = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    odometer = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    
    # Insurance
    insurance_provider = models.CharField(max_length=100, blank=True)
    insurance_policy_number = models.CharField(max_length=50, blank=True)
    insurance_expiry = models.DateField(null=True, blank=True)
    insurance_amount = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    
    # Ownership
    ownership_type = models.CharField(max_length=50, blank=True)  # owned, leased, rented
    purchase_date = models.DateField(null=True, blank=True)
    purchase_price = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    
    # Documents
    registration_expiry = models.DateField(null=True, blank=True)
    inspection_expiry = models.DateField(null=True, blank=True)
    
    # Assigned Driver
    assigned_driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name='assigned_vehicles')
    
    # Tracking
    last_known_lat = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    last_known_lng = models.DecimalField(max_digits=9, decimal_places=6, null=True, blank=True)
    last_updated = models.DateTimeField(null=True, blank=True)
    
    # Photo
    photo = models.ImageField(upload_to='vehicles/', blank=True, null=True)
    
    # Notes
    notes = models.TextField(blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'vehicles'
        ordering = ['-created_at']
        unique_together = ['company', 'plate_number']
    
    def __str__(self):
        return f"{self.plate_number} - {self.make} {self.model}"
    
    @property
    def age_years(self):
        from datetime import date
        return date.today().year - self.year


class VehicleDocument(models.Model):
    """Vehicle documents (registration, insurance, etc.)"""
    
    class DocumentType(models.TextChoices):
        REGISTRATION = 'registration', 'Registration'
        INSURANCE = 'insurance', 'Insurance'
        INSPECTION = 'inspection', 'Inspection'
        PERMIT = 'permit', 'Permit'
        OTHER = 'other', 'Other'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    vehicle = models.ForeignKey(Vehicle, on_delete=models.CASCADE, related_name='documents')
    document_type = models.CharField(max_length=20, choices=DocumentType.choices)
    title = models.CharField(max_length=200)
    file = models.FileField(upload_to='vehicle_documents/')
    expiry_date = models.DateField(null=True, blank=True)
    notes = models.TextField(blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'vehicle_documents'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.title}"


class VehicleInspection(models.Model):
    """Vehicle inspection records"""
    
    class InspectionType(models.TextChoices):
        PRE_TRIP = 'pre_trip', 'Pre-Trip'
        POST_TRIP = 'post_trip', 'Post-Trip'
        PERIODIC = 'periodic', 'Periodic'
        ANNUAL = 'annual', 'Annual'
    
    class Result(models.TextChoices):
        PASS = 'pass', 'Pass'
        FAIL = 'fail', 'Fail'
        NEEDS_ATTENTION = 'needs_attention', 'Needs Attention'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    vehicle = models.ForeignKey(Vehicle, on_delete=models.CASCADE, related_name='inspections')
    driver = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True)
    inspection_type = models.CharField(max_length=20, choices=InspectionType.choices)
    result = models.CharField(max_length=20, choices=Result.choices)
    
    checklist_items = models.JSONField(default=list)  # [{item: str, status: str, notes: str}]
    photos = models.JSONField(default=list)  # List of photo URLs
    notes = models.TextField(blank=True)
    odometer_reading = models.DecimalField(max_digits=10, decimal_places=2, null=True)
    
    inspected_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'vehicle_inspections'
        ordering = ['-inspected_at']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.inspection_type} - {self.result}"


class VehicleHistory(models.Model):
    """Vehicle history/audit trail"""
    
    class ActionType(models.TextChoices):
        CREATED = 'created', 'Created'
        UPDATED = 'updated', 'Updated'
        ASSIGNED = 'assigned', 'Assigned'
        UNASSIGNED = 'unassigned', 'Unassigned'
        STATUS_CHANGED = 'status_changed', 'Status Changed'
        DOCUMENT_ADDED = 'document_added', 'Document Added'
        INSPECTION = 'inspection', 'Inspection'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    vehicle = models.ForeignKey(Vehicle, on_delete=models.CASCADE, related_name='history')
    action = models.CharField(max_length=20, choices=ActionType.choices)
    performed_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True)
    details = models.JSONField(default=dict)
    timestamp = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'vehicle_history'
        ordering = ['-timestamp']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.action}"
