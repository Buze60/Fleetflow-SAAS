from django.urls import path
from . import views

app_name = 'vehicles'

urlpatterns = [
    path('', views.VehicleListView.as_view(), name='vehicle-list'),
    path('stats/', views.vehicle_stats, name='vehicle-stats'),
    path('<uuid:pk>/', views.VehicleDetailView.as_view(), name='vehicle-detail'),
    path('<uuid:vehicle_id>/documents/', views.VehicleDocumentListView.as_view(), name='vehicle-documents'),
    path('<uuid:vehicle_id>/inspections/', views.VehicleInspectionListView.as_view(), name='vehicle-inspections'),
    path('<uuid:vehicle_id>/history/', views.VehicleHistoryView.as_view(), name='vehicle-history'),
]
