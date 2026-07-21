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
  Future<List<Vehicle>> getVehicles() async {
    final response = await _dio.get('/vehicles/');
    return (response.data['results'] as List)
        .map((v) => Vehicle.fromJson(v))
        .toList();
  }

  // Drivers
  Future<List<dynamic>> getDrivers() async {
    final response = await _dio.get('/drivers/');
    return response.data['results'];
  }

  // Trips
  Future<List<Trip>> getTrips({String? status}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    
    final response = await _dio.get('/trips/', queryParameters: params);
    return (response.data['results'] as List)
        .map((t) => Trip.fromJson(t))
        .toList();
  }

  // Fuel
  Future<List<dynamic>> getFuelRequests({String? status}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    
    final response = await _dio.get('/fuel/requests/', queryParameters: params);
    return response.data['results'];
  }

  Future<void> approveFuelRequest(String id, Map<String, dynamic> data) async {
    await _dio.post('/fuel/requests/$id/approve/', data: data);
  }

  Future<void> rejectFuelRequest(String id, {String? reason}) async {
    await _dio.post('/fuel/requests/$id/reject/', data: {
      if (reason != null) 'reason': reason,
    });
  }

  // Maintenance
  Future<List<dynamic>> getMaintenanceRequests({String? status}) async {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status;
    
    final response = await _dio.get('/maintenance/requests/', queryParameters: params);
    return response.data['results'];
  }

  Future<void> approveMaintenance(String id, Map<String, dynamic> data) async {
    await _dio.post('/maintenance/requests/$id/approve/', data: data);
  }

  Future<void> rejectMaintenance(String id, {String? reason}) async {
    await _dio.post('/maintenance/requests/$id/reject/', data: {
      if (reason != null) 'reason': reason,
    });
  }

  // Tracking
  Future<List<dynamic>> getLiveVehicles() async {
    final response = await _dio.get('/tracking/live/');
    return response.data;
  }

  // Stats
  Future<Map<String, dynamic>> getDashboardStats() async {
    final responses = await Future.wait([
      _dio.get('/vehicles/stats/'),
      _dio.get('/drivers/stats/'),
      _dio.get('/trips/stats/'),
      _dio.get('/fuel/stats/'),
    ]);
    
    return {
      'vehicles': responses[0].data,
      'drivers': responses[1].data,
      'trips': responses[2].data,
      'fuel': responses[3].data,
    };
  }
}
