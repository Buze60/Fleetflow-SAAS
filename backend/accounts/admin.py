from django.contrib import admin
from django.contrib.auth.admin import UserAdmin
from .models import User, UserSession


@admin.register(User)
class CustomUserAdmin(UserAdmin):
    list_display = ['username', 'email', 'first_name', 'last_name', 'role', 'company', 'is_active']
    list_filter = ['role', 'company', 'is_active']
    search_fields = ['username', 'email', 'first_name', 'last_name']
    fieldsets = UserAdmin.fieldsets + (
        ('FleetFlow Info', {'fields': ('role', 'phone_number', 'profile_picture', 'company',
                                       'license_number', 'license_expiry', 'license_class')}),
    )


@admin.register(UserSession)
class UserSessionAdmin(admin.ModelAdmin):
    list_display = ['user', 'device_id', 'device_type', 'last_active']
    list_filter = ['device_type']
    search_fields = ['user__username', 'device_id']
