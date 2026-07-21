from rest_framework import serializers
from .models import Garage, SparePart, MaintenanceRequest, MaintenanceRecord, ServiceReminder


class GarageSerializer(serializers.ModelSerializer):
    class Meta:
        model = Garage
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class SparePartSerializer(serializers.ModelSerializer):
    is_low_stock = serializers.BooleanField(read_only=True)
    
    class Meta:
        model = SparePart
        fields = '__all__'
        read_only_fields = ['id', 'created_at', 'updated_at']


class MaintenanceRequestSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    requested_by_name = serializers.CharField(source='requested_by.get_full_name', read_only=True)
    approved_by_name = serializers.CharField(source='approved_by.get_full_name', read_only=True)
    
    class Meta:
        model = MaintenanceRequest
        fields = ['id', 'company', 'request_number', 'vehicle', 'vehicle_plate',
                  'requested_by', 'requested_by_name', 'maintenance_type', 'priority',
                  'title', 'description', 'odometer_reading', 'garage', 'status',
                  'approved_by', 'approved_by_name', 'approved_at', 'estimated_cost',
                  'actual_cost', 'photos', 'notes', 'created_at', 'updated_at']
        read_only_fields = ['id', 'company', 'approved_by', 'approved_at',
                           'created_at', 'updated_at']


class MaintenanceRequestListSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    requested_by_name = serializers.CharField(source='requested_by.get_full_name', read_only=True)
    
    class Meta:
        model = MaintenanceRequest
        fields = ['id', 'request_number', 'vehicle_plate', 'vehicle',
                  'requested_by', 'requested_by_name', 'maintenance_type', 'priority',
                  'title', 'description', 'odometer_reading', 'status',
                  'estimated_cost', 'notes', 'created_at']


class MaintenanceRecordSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    
    class Meta:
        model = MaintenanceRecord
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class ServiceReminderSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    
    class Meta:
        model = ServiceReminder
        fields = '__all__'
        read_only_fields = ['id', 'created_at', 'updated_at']
