import 'package:dio/dio.dart';

class AuthApi {
  final Dio _dio;

  AuthApi([Dio? dio]) : _dio = dio ?? Dio();

  /// Registers a new user. Expects a payload matching the backend shape.
  /// Example payload:
  /// {
  ///  "name": "John Doe",
  ///  "email": "john@example.com",
  ///  "password": "...",
  ///  "role": "patient",
  ///  "patientInfo": { ... }
  /// }
  Future<Response> register(Map<String, dynamic> payload) async {
    final url = 'http://localhost:3000/api/auth/register';
    try {
      final resp = await _dio.post(url, data: payload);
      return resp;
    } on DioError catch (e) {
      // Re-throw for caller to handle; include server response if available
      if (e.response != null) throw e.response!;
      rethrow;
    }
  }
}
