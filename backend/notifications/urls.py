from django.urls import path
from . import views

app_name = 'notifications'

urlpatterns = [
    path('templates/', views.NotificationTemplateListView.as_view(), name='notification-templates'),
    path('', views.NotificationListView.as_view(), name='notification-list'),
    path('count/', views.notification_count, name='notification-count'),
    path('mark-all-read/', views.mark_all_notifications_read, name='mark-all-read'),
    path('<uuid:pk>/', views.NotificationDetailView.as_view(), name='notification-detail'),
    path('<uuid:notification_id>/read/', views.mark_notification_read, name='mark-read'),
]
