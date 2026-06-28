import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart'; // <-- Import Dio wajib ada buat intercept catch
import '../../../../core/network/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _namaUser;

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get namaUser => _namaUser;

  Future<void> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    if (token != null) {
      _isLoggedIn = true;
      _namaUser = prefs.getString('user_name');
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.login(email, password);
      final token = response.data['access_token'];
      final userData = response.data['data'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', token);
      await prefs.setString('user_name', userData['nama_lengkap'] ?? '');

      _isLoggedIn = true;
      _namaUser = userData['nama_lengkap'];
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Login gagal.';
      } else {
        _errorMessage = 'Tidak dapat terhubung ke server Laravel.';
      }
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String nama, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _apiService.register(nama, email, password);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      // FIX REAL ERROR: Menampilkan pesan asli kegagalan dari response Laravel bapak-bapak backend
      if (e is DioException && e.response != null) {
        _errorMessage = e.response?.data['message'] ?? 'Registrasi gagal.';
      } else {
        _errorMessage = 'Gagal registrasi. Pastikan php artisan serve menyala.';
      }
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _apiService.logout();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    
    _isLoggedIn = false;
    _namaUser = null;
    notifyListeners();
  }
}