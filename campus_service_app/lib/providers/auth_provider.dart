import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../models/user.dart';
import '../services/api_service.dart';

/// Status autentikasi aplikasi beserta data pengguna yang sedang masuk.
class AuthProvider extends ChangeNotifier {
  AuthProvider();

  static const String _tokenKey = 'campus_service_token';

  final ApiService _api = ApiService.instance;

  User? _user;
  bool _initialized = false;
  bool _busy = false;

  User? get user => _user;
  bool get initialized => _initialized;
  bool get busy => _busy;
  bool get isLoggedIn => _user != null;
  bool get isAdmin => _user?.isAdmin ?? false;

  /// Pulihkan sesi dari token yang tersimpan.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);

    if (token != null && token.isNotEmpty) {
      ApiClient.instance.setToken(token);
      try {
        _user = await _api.me();
      } on ApiException {
        await prefs.remove(_tokenKey);
        ApiClient.instance.setToken(null);
        _user = null;
      } catch (_) {
        // Gagal menghubungi server: biarkan token tersimpan untuk dicoba lagi.
      }
    }

    _initialized = true;
    notifyListeners();
  }

  Future<void> _persistToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> _clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    ApiClient.instance.setToken(null);
  }

  Future<void> login(String email, String password) async {
    _busy = true;
    notifyListeners();
    try {
      final result = await _api.login(email, password);
      ApiClient.instance.setToken(result.token);
      await _persistToken(result.token);
      _user = result.user;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String nama,
    required String nim,
    required String email,
    required String password,
    required String konfirmasiPassword,
  }) async {
    _busy = true;
    notifyListeners();
    try {
      final result = await _api.register(
        nama: nama,
        nim: nim,
        email: email,
        password: password,
        konfirmasiPassword: konfirmasiPassword,
      );
      ApiClient.instance.setToken(result.token);
      await _persistToken(result.token);
      _user = result.user;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _busy = true;
    notifyListeners();
    try {
      await _api.logout();
    } catch (_) {
      // Abaikan kegagalan jaringan saat keluar.
    } finally {
      await _clearToken();
      _user = null;
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    if (!isLoggedIn) return;
    try {
      _user = await _api.me();
      notifyListeners();
    } catch (_) {
      // Biarkan data lama bila gagal memuat.
    }
  }

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }
}
