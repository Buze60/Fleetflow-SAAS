from rest_framework import serializers
from .models import GPSTracking, Geofence, GeofenceAlert


class GPSTrackingSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    
    class Meta:
        model = GPSTracking
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class GeofenceSerializer(serializers.ModelSerializer):
    class Meta:
        model = Geofence
        fields = '__all__'
        read_only_fields = ['id', 'created_at', 'updated_at']


class GeofenceAlertSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    geofence_name = serializers.CharField(source='geofence.name', read_only=True)
    
    class Meta:
        model = GeofenceAlert
        fields = '__all__'
        read_only_fields = ['id', 'triggered_at']


class LiveVehicleSerializer(serializers.ModelSerializer):
    """Serializer for live tracking view"""
    assigned_driver_name = serializers.CharField(source='assigned_driver.get_full_name', read_only=True)
    
    class Meta:
        model = GPSTracking
        fields = ['id', 'vehicle', 'vehicle_plate', 'assigned_driver_name',
                  'latitude', 'longitude', 'speed', 'heading', 'ignition_on',
                  'moving', 'recorded_at']
