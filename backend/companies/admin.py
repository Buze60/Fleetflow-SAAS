from django.contrib import admin
from .models import Company, CompanySettings


@admin.register(Company)
class CompanyAdmin(admin.ModelAdmin):
    list_display = ['name', 'slug', 'subscription_plan', 'is_active', 'created_at']
    list_filter = ['subscription_plan', 'is_active']
    search_fields = ['name', 'slug']


@admin.register(CompanySettings)
class CompanySettingsAdmin(admin.ModelAdmin):
    list_display = ['company']
