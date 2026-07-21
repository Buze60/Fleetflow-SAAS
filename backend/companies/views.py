from rest_framework import generics, permissions
from .models import Company, CompanySettings
from .serializers import CompanySerializer, CompanyCreateSerializer, CompanySettingsSerializer


class CompanyListView(generics.ListCreateAPIView):
    queryset = Company.objects.all()
    permission_classes = [permissions.IsAuthenticated]
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return CompanyCreateSerializer
        return CompanySerializer
    
    def get_queryset(self):
        if self.request.user.role == 'super_admin':
            return Company.objects.all()
        return Company.objects.filter(id=self.request.user.company_id)


class CompanyDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = CompanySerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        if self.request.user.role == 'super_admin':
            return Company.objects.all()
        return Company.objects.filter(id=self.request.user.company_id)


class CompanySettingsView(generics.RetrieveUpdateAPIView):
    serializer_class = CompanySettingsSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_object(self):
        company = self.request.user.company
        settings, _ = CompanySettings.objects.get_or_create(company=company)
        return settings
