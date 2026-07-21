from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from django.utils import timezone
from .models import Garage, SparePart, MaintenanceRequest, MaintenanceRecord, ServiceReminder
from .serializers import (
    GarageSerializer, SparePartSerializer, MaintenanceRequestSerializer,
    MaintenanceRequestListSerializer, MaintenanceRecordSerializer,
    ServiceReminderSerializer
)


class GarageListView(generics.ListCreateAPIView):
    serializer_class = GarageSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Garage.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class SparePartListView(generics.ListCreateAPIView):
    serializer_class = SparePartSerializer
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [filters.SearchFilter]
    search_fields = ['name', 'part_number']
    
    def get_queryset(self):
        return SparePart.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class MaintenanceRequestListView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['status', 'priority', 'maintenance_type', 'vehicle']
    search_fields = ['request_number', 'title']
    ordering_fields = ['created_at', 'priority']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return MaintenanceRequestSerializer
        return MaintenanceRequestListSerializer
    
    def get_queryset(self):
        return MaintenanceRequest.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        import uuid
        request_number = f"MAINT-{uuid.uuid4().hex[:8].upper()}"
        serializer.save(company=self.request.user.company, request_number=request_number, requested_by=self.request.user)


class MaintenanceRequestDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = MaintenanceRequestSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return MaintenanceRequest.objects.filter(company=self.request.user.company)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def approve_maintenance(request, request_id):
    """Approve a maintenance request"""
    maintenance = MaintenanceRequest.objects.get(id=request_id, company=request.user.company)
    
    if maintenance.status != 'pending':
        return Response({'detail': 'Request is not pending'}, status=400)
    
    maintenance.status = 'approved'
    maintenance.approved_by = request.user
    maintenance.approved_at = timezone.now()
    maintenance.estimated_cost = request.data.get('estimated_cost', maintenance.estimated_cost)
    maintenance.garage_id = request.data.get('garage_id', maintenance.garage_id)
    maintenance.save()
    
    return Response(MaintenanceRequestSerializer(maintenance).data)


class ServiceReminderListView(generics.ListCreateAPIView):
    serializer_class = ServiceReminderSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return ServiceReminder.objects.filter(vehicle__company=self.request.user.company)
