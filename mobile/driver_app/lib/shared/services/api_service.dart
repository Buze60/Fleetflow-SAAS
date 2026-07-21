import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../models/vehicle.dart';
import '../models/trip.dart';

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

class ApiService {
  static String get baseUrl {
    if (kIsWeb) return 'http://127.0.0.1:8000/api/v1';
    return 'http://localhost:8000/api/v1';
  }

  late final Dio _dio;
  final _box = Hive.box('settings');

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = _box.get('access_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          try {
            await _refreshToken();
            final retryResponse = await _retry(error.requestOptions);
            handler.resolve(retryResponse);
          } catch (e) {
            handler.next(error);
          }
        } else {
          handler.next(error);
        }
      },
    ));
  }

  Future<Response> _retry(RequestOptions requestOptions) async {
    final token = _box.get('access_token');
    requestOptions.headers['Authorization'] = 'Bearer $token';
    return _dio.fetch(requestOptions);
  }

  Future<void> _refreshToken() async {
    final refreshToken = _box.get('refresh_token');
    if (refreshToken == null) throw Exception('No refresh token');
    
    final response = await _dio.post(
      '/accounts/token/refresh/',
      data: {'refresh': refreshToken},
    );
    
    _box.put('access_token', response.data['access']);
  }

  // Auth
  Future<Map<String, dynamic>> login(String username, String password) async {
    final response = await _dio.post('/accounts/login/', data: {
      'username': username,
      'password': password,
    });
    
    _box.put('access_token', response.data['tokens']['access']);
    _box.put('refresh_token', response.data['tokens']['refresh']);
    
    return response.data;
  }

  Future<void> logout() async {
    try {
      await _dio.post('/accounts/logout/');
    } finally {
      _box.delete('access_token');
      _box.delete('refresh_token');
    }
  }

  Future<User> getProfile() async {
    final response = await _dio.get('/accounts/profile/');
    return User.fromJson(response.data);
  }

  // Vehicles
  Future<List<Vehicle>> getAssignedVehicles() async {
    final response = await _dio.get('/vehicles/', queryParameters: {
      'assigned_driver': 'me',
    });
    return (response.data['results'] as List)
        .map((v) => Vehicle.fromJson(v))
        .toList();
  }

  Future<Vehicle> getVehicle(String id) async {
    final response = await _dio.get('/vehicles/$id/');
    return Vehicle.fromJson(response.data);
  }

  // Trips
  Future<List<Trip>> getMyTrips({String? status}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    
    final response = await _dio.get('/trips/', queryParameters: params);
    return (response.data['results'] as List)
        .map((t) => Trip.fromJson(t))
        .toList();
  }

  Future<Trip> getTrip(String id) async {
    final response = await _dio.get('/trips/$id/');
    return Trip.fromJson(response.data);
  }

  Future<void> startTrip(String tripId, double odometer) async {
    await _dio.post('/trips/$tripId/start/', data: {
      'start_odometer': odometer,
    });
  }

  Future<void> endTrip(String tripId, {
    required double odometer,
    required double distance,
    required double fuel,
  }) async {
    await _dio.post('/trips/$tripId/end/', data: {
      'end_odometer': odometer,
      'actual_distance_km': distance,
      'actual_fuel_liters': fuel,
    });
  }

  // Fuel
  Future<void> requestFuel({
    required String vehicleId,
    required double liters,
    required double odometer,
    String? tripId,
    String? notes,
  }) async {
    await _dio.post('/fuel/requests/', data: {
      'vehicle': vehicleId,
      'requested_liters': liters,
      'odometer_reading': odometer,
      'trip': tripId,
      'notes': notes,
    });
  }

  // Maintenance
  Future<void> requestMaintenance({
    required String vehicleId,
    required String type,
    required String priority,
    required String title,
    required String description,
    required double odometer,
  }) async {
    await _dio.post('/maintenance/requests/', data: {
      'vehicle': vehicleId,
      'maintenance_type': type,
      'priority': priority,
      'title': title,
      'description': description,
      'odometer_reading': odometer,
    });
  }

  // Inspection
  Future<void> submitInspection({
    required String vehicleId,
    required String type,
    required String result,
    required List<Map<String, dynamic>> checklist,
    double? odometer,
    String? notes,
  }) async {
    await _dio.post('/vehicles/$vehicleId/inspections/', data: {
      'inspection_type': type,
      'result': result,
      'checklist_items': checklist,
      'odometer_reading': odometer,
      'notes': notes,
    });
  }

  // Location
  Future<void> recordLocation({
    required String vehicleId,
    required double lat,
    required double lng,
    required double speed,
    double? odometer,
  }) async {
    await _dio.post('/tracking/location/', data: {
      'vehicle': vehicleId,
      'latitude': lat,
      'longitude': lng,
      'speed': speed,
      'odometer': odometer,
      'recorded_at': DateTime.now().toIso8601String(),
    });
  }

  // Notifications
  Future<List<dynamic>> getNotifications() async {
    final response = await _dio.get('/notifications/');
    return response.data['results'];
  }

  Future<int> getUnreadCount() async {
    final response = await _dio.get('/notifications/count/');
    return response.data['unread_count'];
  }
}
