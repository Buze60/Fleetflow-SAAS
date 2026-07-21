from rest_framework import generics, permissions, filters
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django_filters.rest_framework import DjangoFilterBackend
from .models import AIInsight, AIReport, AIChatLog
from .serializers import AIInsightSerializer, AIReportSerializer, AIChatLogSerializer


class AIInsightListView(generics.ListAPIView):
    serializer_class = AIInsightSerializer
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.OrderingFilter]
    filterset_fields = ['insight_type', 'severity', 'is_read', 'is_dismissed']
    ordering_fields = ['generated_at', 'severity']
    
    def get_queryset(self):
        return AIInsight.objects.filter(company=self.request.user.company)


class AIInsightDetailView(generics.RetrieveUpdateAPIView):
    serializer_class = AIInsightSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return AIInsight.objects.filter(company=self.request.user.company)


class AIReportListView(generics.ListCreateAPIView):
    serializer_class = AIReportSerializer
    permission_classes = [permissions.IsAuthenticated]
    filter_backends = [DjangoFilterBackend, filters.OrderingFilter]
    filterset_fields = ['report_type']
    ordering_fields = ['generated_at']
    
    def get_queryset(self):
        return AIReport.objects.filter(company=self.request.user.company)
    
    def perform_create(self, serializer):
        serializer.save(company=self.request.user.company, generated_by=self.request.user)


class AIReportDetailView(generics.RetrieveAPIView):
    serializer_class = AIReportSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return AIReport.objects.filter(company=self.request.user.company)


class AIChatLogListView(generics.ListAPIView):
    serializer_class = AIChatLogSerializer
    permission_classes = [permissions.IsAuthenticated]
    
    def get_queryset(self):
        return AIChatLog.objects.filter(user=self.request.user)


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def ai_chat(request):
    """Chat with AI about reports and data"""
    query = request.data.get('query', '')
    
    # This is a placeholder - implement actual AI logic
    response_text = f"I received your query: {query}. AI analysis will be implemented here."
    
    chat_log = AIChatLog.objects.create(
        company=request.user.company,
        user=request.user,
        query=query,
        response=response_text,
        context={}
    )
    
    return Response({
        'response': response_text,
        'chat_id': chat_log.id
    })


@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def mark_insight_read(request, insight_id):
    """Mark an insight as read"""
    insight = AIInsight.objects.get(id=insight_id, company=request.user.company)
    insight.is_read = True
    insight.save()
    
    return Response({'message': 'Insight marked as read'})
