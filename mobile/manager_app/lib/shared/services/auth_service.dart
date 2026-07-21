import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import '../models/user.dart';
import 'api_service.dart';

const _allowedManagerRoles = {'manager', 'company_admin', 'super_admin'};

final authServiceProvider = ChangeNotifierProvider<AuthService>((ref) {
  return AuthService(ref.watch(apiServiceProvider));
});

class AuthService extends ChangeNotifier {
  final ApiService _api;
  final _box = Hive.box('settings');

  AuthService(this._api);

  bool get isAuthenticated =>
      _box.get('access_token') != null || _box.get('demo_mode') == true;

  bool get isDemoMode => _box.get('demo_mode') == true;

  User? get currentUser {
    if (isDemoMode) {
      return User(
        id: 'demo-001',
        username: 'demo_manager',
        email: 'manager@fleetflow.com',
        firstName: 'Demo',
        lastName: 'Manager',
        role: 'manager',
        phoneNumber: '+251 91 000 0000',
        profilePicture: null,
        companyId: 'demo-company',
        isActive: true,
        createdAt: DateTime.now(),
      );
    }
    final userData = _box.get('current_user');
    if (userData != null) {
      return User.fromJson(Map<String, dynamic>.from(userData));
    }
    return null;
  }

  void enterDemoMode() {
    _box.put('demo_mode', true);
    notifyListeners();
  }

  void exitDemoMode() {
    _box.delete('demo_mode');
  }

  Future<User> login(String username, String password) async {
    _clearLocal();
    final result = await _api.login(username, password);
    final user = User.fromJson(result['user']);

    if (!_allowedManagerRoles.contains(user.role)) {
      _clearLocal();
      throw Exception(
        'Access denied. This account is registered as "${user.role}". '
        'Please use the correct FleetFlow app for your role.',
      );
    }

    _box.put('current_user', user.toJson());
    notifyListeners();
    return user;
  }

  Future<void> logout() async {
    final wasDemo = isDemoMode;
    exitDemoMode();
    if (!wasDemo) {
      try {
        await _api.logout();
      } catch (_) {}
    }
    _clearLocal();
    notifyListeners();
  }

  void _clearLocal() {
    _box.delete('current_user');
    _box.delete('access_token');
    _box.delete('refresh_token');
    _box.delete('demo_mode');
  }

  Future<User> refreshProfile() async {
    if (isDemoMode) return currentUser!;
    final user = await _api.getProfile();
    _box.put('current_user', user.toJson());
    notifyListeners();
    return user;
  }
}
