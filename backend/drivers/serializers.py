from rest_framework import serializers
from .models import Driver, DriverDocument, DriverViolation


class DriverDocumentSerializer(serializers.ModelSerializer):
    class Meta:
        model = DriverDocument
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class DriverViolationSerializer(serializers.ModelSerializer):
    driver_name = serializers.CharField(source='driver.user.get_full_name', read_only=True)
    
    class Meta:
        model = DriverViolation
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class DriverSerializer(serializers.ModelSerializer):
    documents = DriverDocumentSerializer(many=True, read_only=True)
    violations = DriverViolationSerializer(many=True, read_only=True)
    full_name = serializers.CharField(source='user.get_full_name', read_only=True)
    email = serializers.CharField(source='user.email', read_only=True)
    phone = serializers.CharField(source='user.phone_number', read_only=True)
    
    class Meta:
        model = Driver
        fields = ['id', 'user', 'full_name', 'email', 'phone', 'company',
                  'date_of_birth', 'gender', 'address', 'emergency_contact_name',
                  'emergency_contact_phone', 'license_number', 'license_class',
                  'license_issue_date', 'license_expiry', 'license_issuing_authority',
                  'employee_id', 'hire_date', 'employment_status', 'total_trips',
                  'total_distance_km', 'average_rating', 'safety_score',
                  'medical_certificate_expiry', 'drug_test_expiry', 'last_training_date',
                  'training_completed', 'current_vehicle', 'violations_count', 'notes',
                  'documents', 'violations', 'created_at', 'updated_at']
        read_only_fields = ['id', 'total_trips', 'total_distance_km', 'average_rating',
                           'safety_score', 'violations_count', 'created_at', 'updated_at']


class DriverListSerializer(serializers.ModelSerializer):
    full_name = serializers.CharField(source='user.get_full_name', read_only=True)
    first_name = serializers.CharField(source='user.first_name', read_only=True)
    last_name = serializers.CharField(source='user.last_name', read_only=True)
    phone_number = serializers.CharField(source='user.phone_number', read_only=True)
    assigned_vehicle = serializers.CharField(source='current_vehicle.plate_number', read_only=True)
    status = serializers.CharField(source='employment_status', read_only=True)
    rating = serializers.DecimalField(source='average_rating', max_digits=3, decimal_places=2, read_only=True)
    
    class Meta:
        model = Driver
        fields = ['id', 'full_name', 'first_name', 'last_name', 'phone_number',
                  'license_number', 'license_expiry', 'employment_status',
                  'status', 'total_trips', 'average_rating', 'rating',
                  'safety_score', 'assigned_vehicle']
