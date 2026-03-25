import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio;

  ApiClient({String baseUrl = "https://metro-dz.onrender.com"})
    : _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
          headers: {"Content-Type": "application/json"},
          validateStatus: (status) => status != null && status < 500,
        ),
      );

  void setToken(String? token) {
    if (token == null || token.isEmpty) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  // ---- GENERIC ----
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> data,
  ) async {
    final res = await _dio.post(path, data: data);
    return Map<String, dynamic>.from(res.data);
  }

  // ---- AUTH ----
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post(
      '/api/login',
      data: {"email": email, "password": password},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    String? birthDate,
  }) async {
    final res = await _dio.post(
      '/api/register',
      data: {
        "full_name": fullName,
        "email": email,
        "phone": phone,
        "password": password,
        "birth_date": birthDate,
      },
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> me() async {
    final res = await _dio.get('/api/profile');
    return Map<String, dynamic>.from(res.data);
  }

  // ---- TICKET ----
  Future<Map<String, dynamic>> ticket() async {
    final res = await _dio.get('/api/ticket');
    return Map<String, dynamic>.from(res.data);
  }

  // ---- SUBSCRIPTIONS ----
  Future<Map<String, dynamic>?> activeSubscriptionByMediaUid(
    String mediaUid,
  ) async {
    final res = await _dio.get(
      '/api/subscriptions/active',
      queryParameters: {"media_uid": mediaUid},
    );
    if (res.data == null) return null;
    return Map<String, dynamic>.from(res.data);
  }

  // ---- ARRIVALS ----
  Future<List<Map<String, dynamic>>> arrivals(String stationName) async {
    final res = await _dio.get(
      '/api/arrivals',
      queryParameters: {"station": stationName},
    );
    final list = (res.data as List).cast<Map>();
    return list.map((e) => Map<String, dynamic>.from(e)).toList();
  }
}
