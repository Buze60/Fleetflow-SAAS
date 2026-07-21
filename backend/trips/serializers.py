from rest_framework import serializers
from .models import Trip, TripUpdate


class TripUpdateSerializer(serializers.ModelSerializer):
    created_by_name = serializers.CharField(source='created_by.get_full_name', read_only=True)
    
    class Meta:
        model = TripUpdate
        fields = '__all__'
        read_only_fields = ['id', 'created_at', 'created_by']


class TripSerializer(serializers.ModelSerializer):
    updates = TripUpdateSerializer(many=True, read_only=True)
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    approved_by_name = serializers.CharField(source='approved_by.get_full_name', read_only=True)
    
    class Meta:
        model = Trip
        fields = ['id', 'company', 'trip_number', 'title', 'purpose', 'vehicle',
                  'vehicle_plate', 'driver', 'driver_name', 'origin', 'origin_lat',
                  'origin_lng', 'destination', 'destination_lat', 'destination_lng',
                  'waypoints', 'scheduled_start', 'scheduled_end', 'actual_start',
                  'actual_end', 'estimated_distance_km', 'actual_distance_km',
                  'estimated_fuel_liters', 'actual_fuel_liters', 'status',
                  'approved_by', 'approved_by_name', 'approved_at',
                  'cancellation_reason', 'start_odometer', 'end_odometer',
                  'passenger_count', 'cargo_description', 'estimated_cost',
                  'actual_cost', 'notes', 'updates', 'created_at', 'updated_at']
        read_only_fields = ['id', 'company', 'approved_by', 'approved_at',
                           'created_at', 'updated_at']


class TripListSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    
    class Meta:
        model = Trip
        fields = ['id', 'trip_number', 'title', 'vehicle', 'vehicle_plate',
                  'driver', 'driver_name', 'origin', 'destination',
                  'scheduled_start', 'scheduled_end', 'actual_start', 'actual_end',
                  'estimated_distance_km', 'actual_distance_km',
                  'estimated_fuel_liters', 'actual_fuel_liters',
                  'status', 'estimated_cost', 'actual_cost', 'created_at']
