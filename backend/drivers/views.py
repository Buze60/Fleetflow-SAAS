from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from .models import Driver, DriverDocument, DriverViolation
from .serializers import (
    DriverSerializer, DriverListSerializer, DriverDocumentSerializer,
    DriverViolationSerializer
)


class DriverListView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['employment_status']
    search_fields = ['user__first_name', 'user__last_name', 'license_number']
    ordering_fields = ['created_at', 'average_rating', 'safety_score']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return DriverSerializer
        return DriverListSerializer
    
    def get_queryset(self):
        return Driver.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class DriverDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = DriverSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Driver.objects.filter(company=self.request.user.company)


class DriverDocumentListView(generics.ListCreateAPIView):
    serializer_class = DriverDocumentSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return DriverDocument.objects.filter(driver__company=self.request.user.company)
    
    def perform_create(self, serializer):
        driver = Driver.objects.get(id=self.kwargs['driver_id'], company=self.request.user.company)
        serializer.save(driver=driver)


class DriverViolationListView(generics.ListCreateAPIView):
    serializer_class = DriverViolationSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return DriverViolation.objects.filter(driver__company=self.request.user.company)
    
    def perform_create(self, serializer):
        driver = Driver.objects.get(id=self.kwargs['driver_id'], company=self.request.user.company)
        serializer.save(driver=driver, reported_by=self.request.user)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def driver_stats(request):
    """Get driver statistics"""
    company = request.user.company
    drivers = Driver.objects.filter(company=company)
    
    return Response({
        'total': drivers.count(),
        'active': drivers.filter(employment_status='active').count(),
        'on_trip': drivers.filter(employment_status='on_trip').count(),
        'on_leave': drivers.filter(employment_status='on_leave').count(),
        'inactive': drivers.filter(employment_status='inactive').count(),
    })
