from django.db import models
import uuid


class Company(models.Model):
    """Company/Tenant model for multi-tenancy"""
    
    class SubscriptionPlan(models.TextChoices):
        BASIC = 'basic', 'Basic (Up to 10 vehicles)'
        STANDARD = 'standard', 'Standard (Up to 100 vehicles)'
        ENTERPRISE = 'enterprise', 'Enterprise (Unlimited)'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    name = models.CharField(max_length=200)
    slug = models.SlugField(unique=True)
    subscription_plan = models.CharField(max_length=20, choices=SubscriptionPlan.choices, default=SubscriptionPlan.BASIC)
    
    # Branding
    logo = models.ImageField(upload_to='company/logos/', blank=True, null=True)
    primary_color = models.CharField(max_length=7, default='#1E40AF')  # Hex color
    secondary_color = models.CharField(max_length=7, default='#3B82F6')
    
    # Contact Information
    email = models.EmailField()
    phone = models.CharField(max_length=20)
    address = models.TextField(blank=True)
    city = models.CharField(max_length=100, blank=True)
    country = models.CharField(max_length=100, default='Ethiopia')
    
    # Settings
    max_vehicles = models.IntegerField(default=10)
    timezone = models.CharField(max_length=50, default='Africa/Addis_Ababa')
    currency = models.CharField(max_length=3, default='ETB')
    
    # Subscription
    subscription_start = models.DateTimeField(null=True, blank=True)
    subscription_end = models.DateTimeField(null=True, blank=True)
    is_active = models.BooleanField(default=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'companies'
        ordering = ['name']
    
    def __str__(self):
        return self.name
    
    @property
    def vehicle_count(self):
        return self.vehicles.count()
    
    @property
    def can_add_vehicle(self):
        return self.vehicle_count < self.max_vehicles


class CompanySettings(models.Model):
    """Configurable settings for each company"""
    
    company = models.OneToOneField(Company, on_delete=models.CASCADE, related_name='settings')
    
    # Vehicle Categories
    vehicle_categories = models.JSONField(default=list, blank=True)
    
    # Fuel Settings
    fuel_approval_required = models.BooleanField(default=True)
    fuel_stations = models.JSONField(default=list, blank=True)
    
    # Maintenance Settings
    maintenance_approval_required = models.BooleanField(default=True)
    preventive_maintenance_interval_km = models.IntegerField(default=10000)
    preventive_maintenance_interval_days = models.IntegerField(default=90)
    
    # Trip Settings
    trip_approval_required = models.BooleanField(default=False)
    gps_tracking_enabled = models.BooleanField(default=True)
    geofencing_enabled = models.BooleanField(default=False)
    
    # Notification Templates
    notification_templates = models.JSONField(default=dict, blank=True)
    
    # Inspection Forms
    inspection_forms = models.JSONField(default=list, blank=True)
    
    # Dashboard Widgets
    dashboard_widgets = models.JSONField(default=list, blank=True)
    
    # Report Templates
    report_templates = models.JSONField(default=list, blank=True)
    
    # Custom Fields
    custom_fields = models.JSONField(default=dict, blank=True)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'company_settings'
    
    def __str__(self):
        return f"Settings for {self.company.name}"
