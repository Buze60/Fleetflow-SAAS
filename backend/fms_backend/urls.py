"""
FleetFlow - Fleet & Vehicle Management System
Main URL Configuration
"""
from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

api_patterns = [
    path('accounts/', include('accounts.urls')),
    path('companies/', include('companies.urls')),
    path('vehicles/', include('vehicles.urls')),
    path('drivers/', include('drivers.urls')),
    path('trips/', include('trips.urls')),
    path('fuel/', include('fuel.urls')),
    path('maintenance/', include('maintenance.urls')),
    path('tracking/', include('tracking.urls')),
    path('expenses/', include('expenses.urls')),
    path('notifications/', include('notifications.urls')),
    path('ai/', include('ai_features.urls')),
]

urlpatterns = [
    path('admin/', admin.site.urls),
    path('api/v1/', include(api_patterns)),
]

if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
    urlpatterns += static(settings.STATIC_URL, document_root=settings.STATIC_ROOT)
