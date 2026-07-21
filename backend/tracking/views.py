from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from django.utils import timezone
from datetime import timedelta
from .models import GPSTracking, Geofence, GeofenceAlert
from .serializers import (
    GPSTrackingSerializer, GeofenceSerializer, GeofenceAlertSerializer,
    LiveVehicleSerializer
)


class GPSTrackingListView(generics.ListCreateAPIView):
    serializer_class = GPSTrackingSerializer
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.OrderingFilter]
    filterset_fields = ['vehicle', 'driver']
    ordering_fields = ['recorded_at']
    
    def get_queryset(self):
        return GPSTracking.objects.filter(vehicle__company=self.request.user.company)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def record_location(request):
    """Record vehicle location (called by driver app)"""
    serializer = GPSTrackingSerializer(data=request.data)
    serializer.is_valid(raise_exception=True)
    
    vehicle = serializer.validated_data['vehicle']
    
    # Update vehicle's last known location
    vehicle.last_known_lat = serializer.validated_data['latitude']
    vehicle.last_known_lng = serializer.validated_data['longitude']
    vehicle.last_updated = timezone.now()
    vehicle.save()
    
    serializer.save()
    
    return Response(serializer.data, status=201)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def live_vehicles(request):
    """Get latest location for all vehicles"""
    company = request.user.company
    
    # Get latest GPS record for each vehicle
    from django.db.models import Max
    latest_locations = GPSTracking.objects.filter(
        vehicle__company=company
    ).values('vehicle').annotate(
        latest_time=Max('recorded_at')
    )
    
    vehicles = []
    for loc in latest_locations:
        latest = GPSTracking.objects.get(
            vehicle_id=loc['vehicle'],
            recorded_at=loc['latest_time']
        )
        vehicles.append(latest)
    
    serializer = LiveVehicleSerializer(vehicles, many=True)
    return Response(serializer.data)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def vehicle_track(request, vehicle_id):
    """Get tracking history for a vehicle"""
    from datetime import timedelta
    days = int(request.query_params.get('days', 1))
    
    tracking = GPSTracking.objects.filter(
        vehicle_id=vehicle_id,
        recorded_at__gte=timezone.now() - timedelta(days=days)
    ).order_by('recorded_at')
    
    serializer = GPSTrackingSerializer(tracking, many=True)
    return Response(serializer.data)


class GeofenceListView(generics.ListCreateAPIView):
    serializer_class = GeofenceSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Geofence.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class GeofenceAlertListView(generics.ListAPIView):
    serializer_class = GeofenceAlertSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return GeofenceAlert.objects.filter(geofence__company=self.request.user.company)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def acknowledge_alert(request, alert_id):
    """Acknowledge a geofence alert"""
    alert = GeofenceAlert.objects.get(id=alert_id)
    alert.acknowledged = True
    alert.acknowledged_by = request.user
    alert.acknowledged_at = timezone.now()
    alert.save()
    
    return Response(GeofenceAlertSerializer(alert).data)
