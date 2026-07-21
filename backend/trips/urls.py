from django.urls import path
from . import views

app_name = 'trips'

urlpatterns = [
    path('', views.TripListView.as_view(), name='trip-list'),
    path('stats/', views.trip_stats, name='trip-stats'),
    path('<uuid:pk>/', views.TripDetailView.as_view(), name='trip-detail'),
    path('<uuid:trip_id>/updates/', views.TripUpdateCreateView.as_view(), name='trip-updates'),
    path('<uuid:trip_id>/start/', views.start_trip, name='start-trip'),
    path('<uuid:trip_id>/end/', views.end_trip, name='end-trip'),
    path('<uuid:trip_id>/approve/', views.approve_trip, name='approve-trip'),
]
