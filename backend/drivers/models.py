from django.db import models
from django.conf import settings
import uuid


class Driver(models.Model):
    """Driver profile model"""
    
    class Status(models.TextChoices):
        ACTIVE = 'active', 'Active'
        INACTIVE = 'inactive', 'Inactive'
        ON_TRIP = 'on_trip', 'On Trip'
        ON_LEAVE = 'on_leave', 'On Leave'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='driver_profile')
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='drivers')
    
    # Personal Information
    date_of_birth = models.DateField(null=True, blank=True)
    gender = models.CharField(max_length=10, blank=True)
    address = models.TextField(blank=True)
    emergency_contact_name = models.CharField(max_length=100, blank=True)
    emergency_contact_phone = models.CharField(max_length=20, blank=True)
    
    # License Information
    license_number = models.CharField(max_length=50)
    license_class = models.CharField(max_length=20)
    license_issue_date = models.DateField(null=True, blank=True)
    license_expiry = models.DateField()
    license_issuing_authority = models.CharField(max_length=100, blank=True)
    
    # Employment
    employee_id = models.CharField(max_length=50, blank=True)
    hire_date = models.DateField(null=True, blank=True)
    employment_status = models.CharField(max_length=20, choices=Status.choices, default=Status.ACTIVE)
    
    # Performance Metrics
    total_trips = models.IntegerField(default=0)
    total_distance_km = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    average_rating = models.DecimalField(max_digits=3, decimal_places=2, default=5.00)
    safety_score = models.DecimalField(max_digits=5, decimal_places=2, default=100.00)
    
    # Documents
    medical_certificate_expiry = models.DateField(null=True, blank=True)
    drug_test_expiry = models.DateField(null=True, blank=True)
    
    # Training
    last_training_date = models.DateField(null=True, blank=True)
    training_completed = models.JSONField(default=list, blank=True)
    
    # Current Assignment
    current_vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.SET_NULL, null=True, blank=True, related_name='current_drivers')
    
    # Violations
    violations_count = models.IntegerField(default=0)
    
    # Notes
    notes = models.TextField(blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'drivers'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.user.get_full_name()} ({self.license_number})"
    
    @property
    def is_license_expired(self):
        from datetime import date
        return self.license_expiry < date.today()


class DriverDocument(models.Model):
    """Driver documents"""
    
    class DocumentType(models.TextChoices):
        LICENSE = 'license', 'Driver License'
        MEDICAL = 'medical', 'Medical Certificate'
        DRUG_TEST = 'drug_test', 'Drug Test'
        TRAINING = 'training', 'Training Certificate'
        OTHER = 'other', 'Other'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name='documents')
    document_type = models.CharField(max_length=20, choices=DocumentType.choices)
    title = models.CharField(max_length=200)
    file = models.FileField(upload_to='driver_documents/')
    expiry_date = models.DateField(null=True, blank=True)
    notes = models.TextField(blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'driver_documents'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.driver.user.get_full_name()} - {self.title}"


class DriverViolation(models.Model):
    """Driver violations record"""
    
    class ViolationType(models.TextChoices):
        SPEEDING = 'speeding', 'Speeding'
        HARSH_BRAKING = 'harsh_braking', 'Harsh Braking'
        SHARP_TURN = 'sharp_turn', 'Sharp Turn'
        IDLING = 'idling', 'Excessive Idling'
        UNAUTHORIZED_STOP = 'unauthorized_stop', 'Unauthorized Stop'
        PHONE_USAGE = 'phone_usage', 'Phone Usage'
        Seatbelt = 'seatbelt', 'Seatbelt Violation'
        OTHER = 'other', 'Other'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    driver = models.ForeignKey(Driver, on_delete=models.CASCADE, related_name='violations')
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.SET_NULL, null=True)
    trip = models.ForeignKey('trips.Trip', on_delete=models.SET_NULL, null=True, blank=True)
    
    violation_type = models.CharField(max_length=30, choices=ViolationType.choices)
    severity = models.CharField(max_length=20)  # low, medium, high, critical
    description = models.TextField(blank=True)
    location = models.CharField(max_length=200, blank=True)
    lat = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    lng = models.DecimalField(max_digits=9, decimal_places=6, null=True)
    
    reported_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, related_name='reported_violations')
    action_taken = models.TextField(blank=True)
    
    occurred_at = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'driver_violations'
        ordering = ['-occurred_at']
    
    def __str__(self):
        return f"{self.driver.user.get_full_name()} - {self.violation_type}"
