import 'package:dio/dio.dart';

abstract class BaseApiService {
  
  Future<dynamic> get(String url, {Map<String, String>? headers,Map<String, dynamic>? queryParams,Options? options});
  Future<dynamic> post(String url, dynamic data, {Map<String, String>? headers,Map<String, dynamic>? queryParams,Options? options});
  Future<dynamic> getDirectory(String url, {Map<String, String>? headers,Map<String, dynamic>? queryParams,Options? options});
  Future<dynamic> put(String url, dynamic data, {Map<String, String>? headers,Options? options});
  Future<dynamic> delete(String url,Options? options);
  Future<dynamic> patch(String url, dynamic data, {Map<String, String>? headers,Options? options});
}
