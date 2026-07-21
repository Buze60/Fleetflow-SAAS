from rest_framework import serializers
from .models import Company, CompanySettings


class CompanySettingsSerializer(serializers.ModelSerializer):
    class Meta:
        model = CompanySettings
        fields = '__all__'
        read_only_fields = ['company']


class CompanySerializer(serializers.ModelSerializer):
    settings = CompanySettingsSerializer(read_only=True)
    vehicle_count = serializers.IntegerField(read_only=True)
    
    class Meta:
        model = Company
        fields = ['id', 'name', 'slug', 'subscription_plan', 'logo', 'primary_color',
                  'secondary_color', 'email', 'phone', 'address', 'city', 'country',
                  'max_vehicles', 'timezone', 'currency', 'subscription_start',
                  'subscription_end', 'is_active', 'vehicle_count', 'settings',
                  'created_at', 'updated_at']
        read_only_fields = ['id', 'created_at', 'updated_at']


class CompanyCreateSerializer(serializers.ModelSerializer):
    class Meta:
        model = Company
        fields = ['name', 'slug', 'email', 'phone', 'address', 'city', 'country']
    
    def create(self, validated_data):
        company = Company.objects.create(**validated_data)
        CompanySettings.objects.create(company=company)
        return company
