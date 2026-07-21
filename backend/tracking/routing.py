from django.urls import re_path
from . import consumers

websocket_urlpatterns = [
    re_path(r'ws/tracking/(?P<vehicle_id>\w+)/$', consumers.VehicleTrackingConsumer.as_asgi()),
    re_path(r'ws/tracking/company/(?P<company_id>\w+)/$', consumers.CompanyTrackingConsumer.as_asgi()),
    re_path(r'ws/notifications/(?P<user_id>\w+)/$', consumers.NotificationConsumer.as_asgi()),
]
