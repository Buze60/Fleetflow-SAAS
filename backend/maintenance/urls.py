from django.urls import path
from . import views

app_name = 'maintenance'

urlpatterns = [
    path('garages/', views.GarageListView.as_view(), name='garage-list'),
    path('spare-parts/', views.SparePartListView.as_view(), name='spare-parts'),
    path('requests/', views.MaintenanceRequestListView.as_view(), name='maintenance-requests'),
    path('requests/<uuid:pk>/', views.MaintenanceRequestDetailView.as_view(), name='maintenance-detail'),
    path('requests/<uuid:request_id>/approve/', views.approve_maintenance, name='approve-maintenance'),
    path('reminders/', views.ServiceReminderListView.as_view(), name='service-reminders'),
]
