from django.contrib import admin
from .models import ExpenseCategory, Expense


@admin.register(ExpenseCategory)
class ExpenseCategoryAdmin(admin.ModelAdmin):
    list_display = ['name', 'is_active']
    list_filter = ['is_active']


@admin.register(Expense)
class ExpenseAdmin(admin.ModelAdmin):
    list_display = ['expense_number', 'vehicle', 'category', 'amount', 'expense_date', 'is_approved']
    list_filter = ['category', 'is_approved', 'payment_method']
    search_fields = ['expense_number', 'description']
    date_hierarchy = 'expense_date'
