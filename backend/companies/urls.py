from django.urls import path
from . import views

app_name = 'companies'

urlpatterns = [
    path('', views.CompanyListView.as_view(), name='company-list'),
    path('<uuid:pk>/', views.CompanyDetailView.as_view(), name='company-detail'),
    path('settings/', views.CompanySettingsView.as_view(), name='company-settings'),
]
