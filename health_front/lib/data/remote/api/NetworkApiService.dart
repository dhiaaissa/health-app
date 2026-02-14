import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'BaseApiService.dart';
import 'AppExceptions.dart';

class NetworkApiService implements BaseApiService {
  final Dio _dio;

  NetworkApiService([Dio? dio]) : _dio = dio ?? Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 15),
    responseType: ResponseType.json,
  )) {
    // Add logging interceptor in debug mode
    assert(() {
      _dio.interceptors.add(
        LogInterceptor(
          requestBody: false,
          responseBody: false,
          logPrint: (o) => debugPrint('[Dio] $o'),
        ),
      );
      return true;
    }());

    // Add retry interceptor for connection errors
    _dio.interceptors.add(_RetryInterceptor(_dio));
  }

  Options _mergeOptions(Options? options, Map<String, String>? headers) {
    final base = options ?? Options();
    if (headers != null) {
      return base.copyWith(headers: {...?base.headers, ...headers});
    }
    return base;
  }

  dynamic _handleResponse(Response response) {
    // Accept both successful status codes and return the data
    return response.data;
  }

  Never _handleDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      throw FetchDataException('Connection timed out');
    }

    final resp = error.response;
    if (resp == null) {
      throw FetchDataException(error.message ?? 'Unexpected network error');
    }

    final status = resp.statusCode ?? 0;
    final message = resp.data is Map && resp.data['message'] != null
        ? resp.data['message'].toString()
        : (resp.statusMessage ?? 'Unknown error');

    switch (status) {
      case 400:
        throw BadRequestException(message);
      case 401:
      case 403:
        throw UnauthorizedException(message);
      case 404:
        throw NotFoundException(message);
      default:
        throw FetchDataException('Error occurred: $message');
    }
  }

  @override
  Future<dynamic> delete(String url, Options? options) async {
    try {
      final resp = await _dio.delete(url, options: options);
      return _handleResponse(resp);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<dynamic> get(String url, {Map<String, String>? headers, Map<String, dynamic>? queryParams, Options? options}) async {
    try {
      final opts = _mergeOptions(options, headers);
      final resp = await _dio.get(url, queryParameters: queryParams, options: opts);
      return _handleResponse(resp);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<dynamic> getDirectory(String url, {Map<String, String>? headers, Map<String, dynamic>? queryParams, Options? options}) async {
    // Same as get for now
    return get(url, headers: headers, queryParams: queryParams, options: options);
  }

  @override
  Future<dynamic> patch(String url, data, {Map<String, String>? headers, Options? options}) async {
    try {
      final opts = _mergeOptions(options, headers);
      final resp = await _dio.patch(url, data: data, options: opts);
      return _handleResponse(resp);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<dynamic> post(String url, data, {Map<String, String>? headers, Map<String, dynamic>? queryParams, Options? options}) async {
    try {
      final opts = _mergeOptions(options, headers);
      final resp = await _dio.post(url, data: data, queryParameters: queryParams, options: opts);
      return _handleResponse(resp);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

  @override
  Future<dynamic> put(String url, data, {Map<String, String>? headers, Options? options}) async {
    try {
      final opts = _mergeOptions(options, headers);
      final resp = await _dio.put(url, data: data, options: opts);
      return _handleResponse(resp);
    } on DioException catch (e) {
      _handleDioError(e);
    }
  }

}

/// Interceptor that retries failed requests for transient network errors.
class _RetryInterceptor extends Interceptor {
  final Dio _dio;
  static const int _maxRetries = 2;

  _RetryInterceptor(this._dio);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // Only retry on connection-related errors (not 4xx/5xx)
    if (_shouldRetry(err)) {
      final retryCount = err.requestOptions.extra['retryCount'] ?? 0;
      if (retryCount < _maxRetries) {
        debugPrint('[RetryInterceptor] Retrying request (${retryCount + 1}/$_maxRetries): ${err.requestOptions.uri}');
        err.requestOptions.extra['retryCount'] = retryCount + 1;

        // Exponential backoff
        await Future.delayed(Duration(milliseconds: (500 * (retryCount + 1)).toInt()));

        try {
          final response = await _dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (e) {
          // Fall through to super handler
        }
      }
    }
    super.onError(err, handler);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError;
  }
}