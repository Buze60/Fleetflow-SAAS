from django.urls import path
from . import views

app_name = 'tracking'

urlpatterns = [
    path('gps/', views.GPSTrackingListView.as_view(), name='gps-list'),
    path('location/', views.record_location, name='record-location'),
    path('live/', views.live_vehicles, name='live-vehicles'),
    path('vehicle/<uuid:vehicle_id>/', views.vehicle_track, name='vehicle-track'),
    path('geofences/', views.GeofenceListView.as_view(), name='geofence-list'),
    path('geofence-alerts/', views.GeofenceAlertListView.as_view(), name='geofence-alerts'),
    path('geofence-alerts/<uuid:alert_id>/acknowledge/', views.acknowledge_alert, name='acknowledge-alert'),
]
