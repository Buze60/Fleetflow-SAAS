from rest_framework import serializers
from .models import ExpenseCategory, Expense


class ExpenseCategorySerializer(serializers.ModelSerializer):
    class Meta:
        model = ExpenseCategory
        fields = '__all__'
        read_only_fields = ['id', 'created_at']


class ExpenseSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    driver_name = serializers.CharField(source='driver.get_full_name', read_only=True)
    category_name = serializers.CharField(source='category.name', read_only=True)
    
    class Meta:
        model = Expense
        fields = ['id', 'company', 'expense_number', 'vehicle', 'vehicle_plate',
                  'driver', 'driver_name', 'category', 'category_name', 'amount',
                  'currency', 'payment_method', 'description', 'receipt', 'trip',
                  'fuel_record', 'maintenance_record', 'is_approved', 'approved_by',
                  'approved_at', 'expense_date', 'notes', 'created_at', 'updated_at']
        read_only_fields = ['id', 'company', 'is_approved', 'approved_by',
                           'approved_at', 'created_at', 'updated_at']


class ExpenseListSerializer(serializers.ModelSerializer):
    vehicle_plate = serializers.CharField(source='vehicle.plate_number', read_only=True)
    category_name = serializers.CharField(source='category.name', read_only=True)
    
    class Meta:
        model = Expense
        fields = ['id', 'expense_number', 'vehicle_plate', 'category_name',
                  'amount', 'currency', 'expense_date', 'is_approved']
