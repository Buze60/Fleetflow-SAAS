from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from django.db import models
from django.utils import timezone
from .models import FuelStation, FuelRequest, FuelRecord
from .serializers import (
    FuelStationSerializer, FuelRequestSerializer, FuelRequestListSerializer,
    FuelRecordSerializer
)


class FuelStationListView(generics.ListCreateAPIView):
    serializer_class = FuelStationSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return FuelStation.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class FuelRequestListView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['status', 'driver', 'vehicle']
    search_fields = ['request_number']
    ordering_fields = ['created_at']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return FuelRequestSerializer
        return FuelRequestListSerializer
    
    def get_queryset(self):
        queryset = FuelRequest.objects.filter(company=self.request.user.company)
        
        # Filter for driver's own requests
        if self.request.user.role == 'driver':
            queryset = queryset.filter(driver=self.request.user)
        
        return queryset
    
    def perform_create(self, serializer):
        import uuid
        request_number = f"FUEL-{uuid.uuid4().hex[:8].upper()}"
        serializer.save(company=self.request.user.company, request_number=request_number, driver=self.request.user)


class FuelRequestDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = FuelRequestSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return FuelRequest.objects.filter(company=self.request.user.company)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def approve_fuel_request(request, request_id):
    """Approve a fuel request"""
    fuel_request = FuelRequest.objects.get(id=request_id, company=request.user.company)
    
    if fuel_request.status != 'pending':
        return Response({'detail': 'Request is not pending'}, status=400)
    
    fuel_request.status = 'approved'
    fuel_request.approved_by = request.user
    fuel_request.approved_at = timezone.now()
    fuel_request.approved_liters = request.data.get('approved_liters', fuel_request.requested_liters)
    fuel_request.price_per_liter = request.data.get('price_per_liter')
    fuel_request.total_amount = fuel_request.approved_liters * (fuel_request.price_per_liter or 0)
    fuel_request.save()
    
    return Response(FuelRequestSerializer(fuel_request).data)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def reject_fuel_request(request, request_id):
    """Reject a fuel request"""
    fuel_request = FuelRequest.objects.get(id=request_id, company=request.user.company)
    
    if fuel_request.status != 'pending':
        return Response({'detail': 'Request is not pending'}, status=400)
    
    fuel_request.status = 'rejected'
    fuel_request.rejection_reason = request.data.get('reason', '')
    fuel_request.save()
    
    return Response(FuelRequestSerializer(fuel_request).data)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def fuel_stats(request):
    """Get fuel statistics"""
    company = request.user.company
    fuel_requests = FuelRequest.objects.filter(company=company)
    fuel_records = FuelRecord.objects.filter(vehicle__company=company)
    
    return Response({
        'total_requests': fuel_requests.count(),
        'pending_requests': fuel_requests.filter(status='pending').count(),
        'approved_requests': fuel_requests.filter(status='approved').count(),
        'total_fuel_liters': float(fuel_records.aggregate(total=models.Sum('liters'))['total'] or 0),
        'total_fuel_cost': float(fuel_records.aggregate(total=models.Sum('cost'))['total'] or 0),
    })
