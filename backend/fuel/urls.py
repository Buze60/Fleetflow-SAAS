from django.urls import path
from . import views

app_name = 'fuel'

urlpatterns = [
    path('stations/', views.FuelStationListView.as_view(), name='fuel-stations'),
    path('requests/', views.FuelRequestListView.as_view(), name='fuel-requests'),
    path('stats/', views.fuel_stats, name='fuel-stats'),
    path('requests/<uuid:pk>/', views.FuelRequestDetailView.as_view(), name='fuel-request-detail'),
    path('requests/<uuid:request_id>/approve/', views.approve_fuel_request, name='approve-fuel'),
    path('requests/<uuid:request_id>/reject/', views.reject_fuel_request, name='reject-fuel'),
]
