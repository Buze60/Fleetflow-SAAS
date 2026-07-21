from django.urls import path
from . import views

app_name = 'ai_features'

urlpatterns = [
    path('insights/', views.AIInsightListView.as_view(), name='ai-insights'),
    path('insights/<uuid:pk>/', views.AIInsightDetailView.as_view(), name='ai-insight-detail'),
    path('insights/<uuid:insight_id>/read/', views.mark_insight_read, name='mark-insight-read'),
    path('reports/', views.AIReportListView.as_view(), name='ai-reports'),
    path('reports/<uuid:pk>/', views.AIReportDetailView.as_view(), name='ai-report-detail'),
    path('chat/', views.ai_chat, name='ai-chat'),
    path('chat/logs/', views.AIChatLogListView.as_view(), name='ai-chat-logs'),
]
