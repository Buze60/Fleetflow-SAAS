from rest_framework import serializers
from .models import FuelStation, FuelRequest, FuelRecord


class FuelStationSerializer(serializers.ModelSerializer):
    class Meta:
        model = FuelStation
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class FuelRequestSerializer(serializers.ModelSerializer):
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    approved_by_name = serializers.CharField(source='approved_by.get_full_name', read_only=True)
    
    class Meta:
        model = FuelRequest
        fields = ['id', 'company', 'request_number', 'driver', 'driver_name',
                  'vehicle', 'vehicle_plate', 'trip', 'fuel_station', 'fuel_type',
                  'requested_liters', 'approved_liters', 'price_per_liter',
                  'total_amount', 'odometer_reading', 'receipt_photo',
                  'receipt_number', 'status', 'approved_by', 'approved_by_name',
                  'approved_at', 'rejection_reason', 'notes', 'is_suspicious',
                  'suspicious_reason', 'created_at', 'updated_at']
        read_only_fields = ['id', 'company', 'approved_by', 'approved_at',
                           'is_suspicious', 'suspicious_reason', 'created_at', 'updated_at']


class FuelRequestListSerializer(serializers.ModelSerializer):
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    
    class Meta:
        model = FuelRequest
        fields = ['id', 'request_number', 'driver_name', 'vehicle_plate',
                  'vehicle', 'requested_liters', 'odometer_reading', 'fuel_station',
                  'estimated_cost', 'status', 'notes', 'created_at']


class FuelRecordSerializer(serializers.ModelSerializer):
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    
    class Meta:
        model = FuelRecord
        fields = '__all__'
        read_only_fields = ['id', 'created_at']
