from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from django.utils import timezone
from .models import Trip, TripUpdate
from .serializers import TripSerializer, TripListSerializer, TripUpdateSerializer


class TripListView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['status', 'driver', 'vehicle']
    search_fields = ['trip_number', 'origin', 'destination']
    ordering_fields = ['scheduled_start', 'created_at', 'status']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return TripSerializer
        return TripListSerializer
    
    def get_queryset(self):
        queryset = Trip.objects.filter(company=self.request.user.company)
        
        # Filter for driver's own trips
        if self.request.user.role == 'driver':
            queryset = queryset.filter(driver=self.request.user)
        
        return queryset
    
    def perform_create(self, serializer):
        import uuid
        trip_number = f"TRIP-{uuid.uuid4().hex[:8].upper()}"
        serializer.save(company=self.request.user.company, trip_number=trip_number)


class TripDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = TripSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Trip.objects.filter(company=self.request.user.company)


class TripUpdateCreateView(generics.CreateAPIView):
    serializer_class = TripUpdateSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def perform_create(self, serializer):
        trip = Trip.objects.get(id=self.kwargs['trip_id'], company=self.request.user.company)
        serializer.save(trip=trip, created_by=self.request.user)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def start_trip(request, trip_id):
    """Start a trip"""
    trip = Trip.objects.get(id=trip_id, company=request.user.company)
    
    if trip.status != 'approved':
        return Response({'detail': 'Trip must be approved first'}, status=400)
    
    trip.status = 'in_progress'
    trip.actual_start = timezone.now()
    trip.start_odometer = request.data.get('start_odometer')
    trip.save()
    
    return Response(TripSerializer(trip).data)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def end_trip(request, trip_id):
    """End a trip"""
    trip = Trip.objects.get(id=trip_id, company=request.user.company)
    
    if trip.status != 'in_progress':
        return Response({'detail': 'Trip is not in progress'}, status=400)
    
    trip.status = 'completed'
    trip.actual_end = timezone.now()
    trip.end_odometer = request.data.get('end_odometer')
    trip.actual_distance_km = request.data.get('actual_distance_km')
    trip.actual_fuel_liters = request.data.get('actual_fuel_liters')
    trip.actual_cost = request.data.get('actual_cost')
    trip.save()
    
    return Response(TripSerializer(trip).data)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def approve_trip(request, trip_id):
    """Approve a trip"""
    trip = Trip.objects.get(id=trip_id, company=request.user.company)
    
    if trip.status != 'pending':
        return Response({'detail': 'Trip is not pending'}, status=400)
    
    trip.status = 'approved'
    trip.approved_by = request.user
    trip.approved_at = timezone.now()
    trip.save()
    
    return Response(TripSerializer(trip).data)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def trip_stats(request):
    """Get trip statistics"""
    company = request.user.company
    trips = Trip.objects.filter(company=company)
    
    return Response({
        'total': trips.count(),
        'pending': trips.filter(status='pending').count(),
        'approved': trips.filter(status='approved').count(),
        'in_progress': trips.filter(status='in_progress').count(),
        'completed': trips.filter(status='completed').count(),
        'cancelled': trips.filter(status='cancelled').count(),
    })
