import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
// FIX IMPORT: Arahkan ke folder pendaftaran
import '../../features/pendaftaran/data/models/mahasantri_model.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://10.66.13.50:8000/api',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/json'},
    ),
  );

  ApiService() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('access_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(e);
        },
      ),
    );
  }

  Future<Response> register(String nama, String email, String password) async {
    return await _dio.post(
      '/mahasantri/register',
      data: {
        'nama_lengkap': nama,
        'email': email,
        'password': password,
        'password_confirmation': password,
      },
    );
  }

  Future<Response> login(String email, String password) async {
    return await _dio.post(
      '/mahasantri/login',
      data: {'email': email, 'password': password, 'device_name': 'flutter'},
    );
  }

  Future<MahasantriStatusModel> getStatusPendaftaran() async {
    try {
      final response = await _dio.get('/mahasantri/status');
      return MahasantriStatusModel.fromJson(response.data);
    } catch (e) {
      throw Exception('Gagal memuat status pendaftaran');
    }
  }

  Future<Response> submitPendaftaran(FormData formData) async {
    return await _dio.post(
      '/mahasantri/pendaftaran/submit',
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );
  }

  Future<void> logout() async {
    try {
      await _dio.post('/mahasantri/logout');
    } finally {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('access_token');
    }
  }
}
