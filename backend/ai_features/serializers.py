from rest_framework import serializers
from .models import AIInsight, AIReport, AIChatLog


class AIInsightSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    
    class Meta:
        model = AIInsight
        fields = ['id', 'company', 'insight_type', 'title', 'description', 'severity',
                  'vehicle', 'vehicle_plate', 'driver', 'driver_name', 'data',
                  'confidence_score', 'recommendation', 'estimated_cost_impact',
                  'is_read', 'is_dismissed', 'action_taken', 'generated_at', 'expires_at']
        read_only_fields = ['id', 'generated_at']


class AIReportSerializer(serializers.ModelSerializer):
    class Meta:
        model = AIReport
        fields = ['id', 'company', 'report_type', 'title', 'date_from', 'date_to',
                  'filters', 'summary', 'data', 'charts', 'generated_by',
                  'pdf_file', 'excel_file', 'generated_at']
        read_only_fields = ['id', 'generated_at']


class AIChatLogSerializer(serializers.ModelSerializer):
    class Meta:
        model = AIChatLog
        fields = ['id', 'company', 'user', 'query', 'response', 'context', 'created_at']
        read_only_fields = ['id', 'created_at']
