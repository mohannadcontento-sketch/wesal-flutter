import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _token;
  Map<String, dynamic>? _user;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get token => _token;
  Map<String, dynamic>? get user => _user;

  final ApiService _apiService;

  AuthProvider(this._apiService) {
    _loadAuth();
  }

  Future<void> _loadAuth() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      _isAuthenticated = _token != null;
      if (_token != null) {
        await _apiService.setAuthToken(_token!);
        await _fetchUser();
      }
    } catch (_) {
      _isAuthenticated = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchUser() async {
    try {
      final profile = await _apiService.fetchProfile();
      if (profile != null) {
        _user = profile;
        notifyListeners();
      }
    } on DioException {
      // silent fail on boot
    }
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _apiService.login(
        email: email,
        password: password,
      );
      if (result.success && result.data != null) {
        _token = 'demo_token';
        _isAuthenticated = true;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);
        await _apiService.setAuthToken(_token!);
        await _fetchUser();
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      _token = null;
      _user = null;
      _isAuthenticated = false;
      await _apiService.clearAuthToken();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiResponse<void>> verifyOtp({required String email, required String otp}) async {
    return await _apiService.verifyOtp(email: email, otp: otp);
  }

  void setUser(Map<String, dynamic> user) {
    _user = user;
    notifyListeners();
  }
}
