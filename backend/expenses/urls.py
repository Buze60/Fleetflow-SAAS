from django.urls import path
from . import views

app_name = 'expenses'

urlpatterns = [
    path('categories/', views.ExpenseCategoryListView.as_view(), name='expense-categories'),
    path('', views.ExpenseListView.as_view(), name='expense-list'),
    path('stats/', views.expense_stats, name='expense-stats'),
    path('<uuid:pk>/', views.ExpenseDetailView.as_view(), name='expense-detail'),
]
