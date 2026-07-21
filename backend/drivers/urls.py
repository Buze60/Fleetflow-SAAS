from django.urls import path
from . import views

app_name = 'drivers'

urlpatterns = [
    path('', views.DriverListView.as_view(), name='driver-list'),
    path('stats/', views.driver_stats, name='driver-stats'),
    path('<uuid:pk>/', views.DriverDetailView.as_view(), name='driver-detail'),
    path('<uuid:driver_id>/documents/', views.DriverDocumentListView.as_view(), name='driver-documents'),
    path('<uuid:driver_id>/violations/', views.DriverViolationListView.as_view(), name='driver-violations'),
]
