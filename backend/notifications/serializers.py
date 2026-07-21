from rest_framework import serializers
from .models import NotificationTemplate, Notification, NotificationLog


class NotificationTemplateSerializer(serializers.ModelSerializer):
    class Meta:
        model = NotificationTemplate
        fields = '__all__'
        read_only_fields = ['id', 'created_at', 'updated_at']


class NotificationSerializer(serializers.ModelSerializer):
    class Meta:
        model = Notification
        fields = ['id', 'user', 'company', 'title', 'message', 'notification_type',
                  'priority', 'reference_type', 'reference_id', 'is_read', 'read_at',
                  'sent_push', 'sent_email', 'sent_sms', 'created_at']
        read_only_fields = ['id', 'created_at']


class NotificationListSerializer(serializers.ModelSerializer):
    class Meta:
        model = Notification
        fields = ['id', 'title', 'message', 'notification_type', 'priority',
                  'reference_type', 'reference_id', 'is_read', 'created_at']
        read_only_fields = ['id', 'created_at']
