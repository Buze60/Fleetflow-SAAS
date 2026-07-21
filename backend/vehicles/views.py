from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from .models import Vehicle, VehicleDocument, VehicleInspection, VehicleHistory
from .serializers import (
    VehicleSerializer, VehicleListSerializer, VehicleDocumentSerializer,
    VehicleInspectionSerializer, VehicleHistorySerializer
)


class VehicleListView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['status', 'category', 'fuel_type']
    search_fields = ['plate_number', 'make', 'model']
    ordering_fields = ['created_at', 'plate_number', 'odometer']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return VehicleSerializer
        return VehicleListSerializer
    
    def get_queryset(self):
        return Vehicle.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class VehicleDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = VehicleSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Vehicle.objects.filter(company=self.request.user.company)


class VehicleDocumentListView(generics.ListCreateAPIView):
    serializer_class = VehicleDocumentSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return VehicleDocument.objects.filter(vehicle__company=self.request.user.company)
    
    def perform_create(self, serializer):
        vehicle = Vehicle.objects.get(id=self.kwargs['vehicle_id'], company=self.request.user.company)
        serializer.save(vehicle=vehicle)


class VehicleInspectionListView(generics.ListCreateAPIView):
    serializer_class = VehicleInspectionSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return VehicleInspection.objects.filter(vehicle__company=self.request.user.company)
    
    def perform_create(self, serializer):
        vehicle = Vehicle.objects.get(id=self.kwargs['vehicle_id'], company=self.request.user.company)
        serializer.save(vehicle=vehicle, driver=self.request.user)


class VehicleHistoryView(generics.ListAPIView):
    serializer_class = VehicleHistorySerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return VehicleHistory.objects.filter(vehicle__company=self.request.user.company)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def vehicle_stats(request):
    """Get vehicle statistics"""
    company = request.user.company
    vehicles = Vehicle.objects.filter(company=company)
    
    return Response({
        'total': vehicles.count(),
        'active': vehicles.filter(status='active').count(),
        'maintenance': vehicles.filter(status='maintenance').count(),
        'inactive': vehicles.filter(status='inactive').count(),
        'retired': vehicles.filter(status='retired').count(),
    })
