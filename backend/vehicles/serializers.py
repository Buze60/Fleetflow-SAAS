from rest_framework import serializers
from .models import Vehicle, VehicleDocument, VehicleInspection, VehicleHistory


class VehicleDocumentSerializer(serializers.ModelSerializer):
    class Meta:
        model = VehicleDocument
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class VehicleInspectionSerializer(serializers.ModelSerializer):
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    
    class Meta:
        model = VehicleInspection
        fields = '__all__'
        read_only_fields = ['id', 'inspected_at']


class VehicleHistorySerializer(serializers.ModelSerializer):
    performed_by_name = serializers.CharField(source='performed_by.get_full_name', read_only=True)
    
    class Meta:
        model = VehicleHistory
        fields = '__all__'
        read_only_fields = ['id', 'timestamp']


class VehicleSerializer(serializers.ModelSerializer):
    documents = VehicleDocumentSerializer(many=True, read_only=True)
    assigned_driver_name = serializers.CharField(source='assigned_driver.get_full_name', read_only=True)
    age_years = serializers.IntegerField(read_only=True)
    
    class Meta:
        model = Vehicle
        fields = ['id', 'plate_number', 'vin', 'engine_number', 'make', 'model',
                  'year', 'color', 'category', 'fuel_type', 'status', 'capacity',
                  'payload_capacity_kg', 'odometer', 'insurance_provider',
                  'insurance_policy_number', 'insurance_expiry', 'insurance_amount',
                  'ownership_type', 'purchase_date', 'purchase_price',
                  'registration_expiry', 'inspection_expiry', 'assigned_driver',
                  'assigned_driver_name', 'last_known_lat', 'last_known_lng',
                  'last_updated', 'photo', 'notes', 'documents', 'age_years',
                  'created_at', 'updated_at']
        read_only_fields = ['id', 'last_known_lat', 'last_known_lng', 'last_updated',
                           'created_at', 'updated_at']


class VehicleListSerializer(serializers.ModelSerializer):
    assigned_driver_name = serializers.CharField(source='assigned_driver.get_full_name', read_only=True)
    assigned_driver = serializers.PrimaryKeyRelatedField(read_only=True)
    
    class Meta:
        model = Vehicle
        fields = ['id', 'plate_number', 'make', 'model', 'year', 'color',
                  'fuel_type', 'capacity', 'status', 'category',
                  'assigned_driver', 'assigned_driver_name', 'last_known_lat',
                  'last_known_lng', 'last_updated', 'odometer', 'photo',
                  'insurance_expiry']
