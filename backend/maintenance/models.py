from django.db import models
from django.conf import settings
import uuid


class Garage(models.Model):
    """Garage/Service center model"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='garages')
    name = models.CharField(max_length=200)
    location = models.CharField(max_length=300)
    phone = models.CharField(max_length=20, blank=True)
    email = models.EmailField(blank=True)
    specialization = models.CharField(max_length=200, blank=True)
    is_active = models.BooleanField(default=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'garages'
        ordering = ['name']
    
    def __str__(self):
        return self.name


class SparePart(models.Model):
    """Spare parts inventory"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='spare_parts')
    part_number = models.CharField(max_length=50)
    name = models.CharField(max_length=200)
    description = models.TextField(blank=True)
    category = models.CharField(max_length=100, blank=True)
    quantity = models.IntegerField(default=0)
    minimum_quantity = models.IntegerField(default=5)
    unit_price = models.DecimalField(max_digits=10, decimal_places=2)
    supplier = models.CharField(max_length=200, blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'spare_parts'
        ordering = ['name']
    
    def __str__(self):
        return f"{self.part_number} - {self.name}"
    
    @property
    def is_low_stock(self):
        return self.quantity <= self.minimum_quantity


class MaintenanceRequest(models.Model):
    """Maintenance request model"""
    
    class Status(models.TextChoices):
        PENDING = 'pending', 'Pending'
        APPROVED = 'approved', 'Approved'
        IN_PROGRESS = 'in_progress', 'In Progress'
        COMPLETED = 'completed', 'Completed'
        CANCELLED = 'cancelled', 'Cancelled'
    
    class Priority(models.TextChoices):
        LOW = 'low', 'Low'
        MEDIUM = 'medium', 'Medium'
        HIGH = 'high', 'High'
        CRITICAL = 'critical', 'Critical'
    
    class MaintenanceType(models.TextChoices):
        PREVENTIVE = 'preventive', 'Preventive'
        CORRECTIVE = 'corrective', 'Corrective'
        EMERGENCY = 'emergency', 'Emergency'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='maintenance_requests')
    
    # Request Details
    request_number = models.CharField(max_length=50, unique=True)
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='maintenance_requests')
    requested_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='maintenance_requests')
    
    # Maintenance Details
    maintenance_type = models.CharField(max_length=20, choices=MaintenanceType.choices)
    priority = models.CharField(max_length=20, choices=Priority.choices, default=Priority.MEDIUM)
    title = models.CharField(max_length=200)
    description = models.TextField()
    
    # Odometer
    odometer_reading = models.DecimalField(max_digits=10, decimal_places=2)
    
    # Garage Assignment
    garage = models.ForeignKey(Garage, on_delete=models.SET_NULL, null=True, blank=True)
    
    # Status
    status = models.CharField(max_length=20, choices=Status.choices, default=Status.PENDING)
    approved_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.SET_NULL, null=True, blank=True, related_name='approved_maintenance')
    approved_at = models.DateTimeField(null=True, blank=True)
    
    # Estimated Cost
    estimated_cost = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    actual_cost = models.DecimalField(max_digits=12, decimal_places=2, null=True, blank=True)
    
    # Photos
    photos = models.JSONField(default=list, blank=True)
    
    # Notes
    notes = models.TextField(blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'maintenance_requests'
        ordering = ['-created_at']
    
    def __str__(self):
        return f"{self.request_number} - {self.vehicle.plate_number}"


class MaintenanceRecord(models.Model):
    """Completed maintenance records"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    maintenance_request = models.OneToOneField(MaintenanceRequest, on_delete=models.CASCADE, related_name='record')
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='maintenance_records')
    
    # Work Details
    work_performed = models.TextField()
    parts_used = models.JSONField(default=list)  # [{part_id, quantity, cost}]
    labor_hours = models.DecimalField(max_digits=6, decimal_places=2, default=0)
    labor_cost = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    parts_cost = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    total_cost = models.DecimalField(max_digits=12, decimal_places=2)
    
    # Garage
    garage = models.ForeignKey(Garage, on_delete=models.SET_NULL, null=True, blank=True)
    mechanic_name = models.CharField(max_length=100, blank=True)
    
    # Next Service
    next_service_km = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    next_service_date = models.DateField(null=True, blank=True)
    
    # Documents
    invoice = models.FileField(upload_to='maintenance_invoices/', blank=True, null=True)
    photos = models.JSONField(default=list, blank=True)
    
    completed_at = models.DateTimeField()
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'maintenance_records'
        ordering = ['-completed_at']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.completed_at}"


class ServiceReminder(models.Model):
    """Service reminders based on mileage/time"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    vehicle = models.ForeignKey('vehicles.Vehicle', on_delete=models.CASCADE, related_name='service_reminders')
    
    service_type = models.CharField(max_length=100)
    description = models.TextField(blank=True)
    
    # Mileage-based
    interval_km = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    last_service_km = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    next_service_km = models.DecimalField(max_digits=10, decimal_places=2, null=True, blank=True)
    
    # Time-based
    interval_days = models.IntegerField(null=True, blank=True)
    last_service_date = models.DateField(null=True, blank=True)
    next_service_date = models.DateField(null=True, blank=True)
    
    is_active = models.BooleanField(default=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'service_reminders'
        ordering = ['next_service_date']
    
    def __str__(self):
        return f"{self.vehicle.plate_number} - {self.service_type}"
