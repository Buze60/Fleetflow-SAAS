from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from django.db import models
from .models import ExpenseCategory, Expense
from .serializers import ExpenseCategorySerializer, ExpenseSerializer, ExpenseListSerializer


class ExpenseCategoryListView(generics.ListCreateAPIView):
    serializer_class = ExpenseCategorySerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return ExpenseCategory.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company)


class ExpenseListView(generics.ListCreateAPIView):
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.SearchFilter, filters.OrderingFilter]
    filterset_fields = ['category', 'vehicle', 'is_approved', 'payment_method']
    search_fields = ['expense_number', 'description']
    ordering_fields = ['expense_date', 'amount', 'created_at']
    
    def get_serializer_class(self):
        if self.request.method == 'POST':
            return ExpenseSerializer
        return ExpenseListSerializer
    
    def get_queryset(self):
        return Expense.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        import uuid
        expense_number = f"EXP-{uuid.uuid4().hex[:8].upper()}"
        serializer.save(company=self.request.user.company, expense_number=expense_number)


class ExpenseDetailView(generics.RetrieveUpdateDestroyAPIView):
    serializer_class = ExpenseSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return Expense.objects.filter(company=self.request.user.company)


@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def expense_stats(request):
    """Get expense statistics"""
    company = request.user.company
    expenses = Expense.objects.filter(company=company)
    
    # Get expenses by category
    from django.db.models import Sum
    by_category = expenses.values('category__name').annotate(
        total=Sum('amount')
    ).order_by('-total')
    
    # Monthly expenses
    from django.db.models.functions import TruncMonth
    monthly = expenses.annotate(
        month=TruncMonth('expense_date')
    ).values('month').annotate(
        total=Sum('amount')
    ).order_by('-month')[:12]
    
    return Response({
        'total_expenses': float(expenses.aggregate(total=Sum('amount'))['total'] or 0),
        'by_category': list(by_category),
        'monthly': list(monthly),
    })
