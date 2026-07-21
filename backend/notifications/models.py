from django.db import models
from django.conf import settings
import uuid


class NotificationTemplate(models.Model):
    """Notification templates"""
    
    class NotificationType(models.TextChoices):
        INSURANCE_EXPIRY = 'insurance_expiry', 'Insurance Expiry'
        LICENSE_EXPIRY = 'license_expiry', 'License Expiry'
        MAINTENANCE_DUE = 'maintenance_due', 'Maintenance Due'
        FUEL_APPROVAL = 'fuel_approval', 'Fuel Approval'
        TRIP_APPROVAL = 'trip_approval', 'Trip Approval'
        INSPECTION_DUE = 'inspection_due', 'Inspection Due'
        VIOLATION = 'violation', 'Violation'
        GEOFENCE_ALERT = 'geofence_alert', 'Geofence Alert'
        SYSTEM = 'system', 'System'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='notification_templates')
    
    notification_type = models.CharField(max_length=30, choices=NotificationType.choices)
    title = models.CharField(max_length=200)
    message_template = models.TextField()
    is_active = models.BooleanField(default=True)
    
    # Channels
    send_push = models.BooleanField(default=True)
    send_email = models.BooleanField(default=False)
    send_sms = models.BooleanField(default=False)
    
    created_at = models.DateTimeField(auto_now_add=True)
    updated_at = models.DateTimeField(auto_now=True)
    
    class Meta:
        db_table = 'notification_templates'
        unique_together = ['company', 'notification_type']
    
    def __str__(self):
        return f"{self.company.name} - {self.notification_type}"


class Notification(models.Model):
    """User notifications"""
    
    class Priority(models.TextChoices):
        LOW = 'low', 'Low'
        MEDIUM = 'medium', 'Medium'
        HIGH = 'high', 'High'
        URGENT = 'urgent', 'Urgent'
    
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='notifications')
    company = models.ForeignKey('companies.Company', on_delete=models.CASCADE, related_name='notifications')
    
    # Content
    title = models.CharField(max_length=200)
    message = models.TextField()
    notification_type = models.CharField(max_length=30)
    priority = models.CharField(max_length=10, choices=Priority.choices, default=Priority.MEDIUM)
    
    # Reference
    reference_type = models.CharField(max_length=50, blank=True)  # vehicle, trip, fuel, etc.
    reference_id = models.UUIDField(null=True, blank=True)
    
    # Status
    is_read = models.BooleanField(default=False)
    read_at = models.DateTimeField(null=True, blank=True)
    
    # Delivery
    sent_push = models.BooleanField(default=False)
    sent_email = models.BooleanField(default=False)
    sent_sms = models.BooleanField(default=False)
    
    created_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'notifications'
        ordering = ['-created_at']
        indexes = [
            models.Index(fields=['user', 'is_read']),
            models.Index(fields=['created_at']),
        ]
    
    def __str__(self):
        return f"{self.title} - {self.user.get_full_name()}"


class NotificationLog(models.Model):
    """Notification delivery logs"""
    id = models.UUIDField(primary_key=True, default=uuid.uuid4, editable=False)
    notification = models.ForeignKey(Notification, on_delete=models.CASCADE, related_name='logs')
    channel = models.CharField(max_length=20)  # push, email, sms
    status = models.CharField(max_length=20)  # sent, failed, pending
    response = models.JSONField(default=dict)
    sent_at = models.DateTimeField(auto_now_add=True)
    
    class Meta:
        db_table = 'notification_logs'
        ordering = ['-sent_at']
    
    def __str__(self):
        return f"{self.notification.title} - {self.channel}"
