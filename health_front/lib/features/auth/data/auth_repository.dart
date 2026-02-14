
import 'package:flutter/foundation.dart';
import 'package:SurgeryPrepa/data/remote/api/ApiEndPoints.dart';
import 'package:SurgeryPrepa/data/remote/api/NetworkApiService.dart';
import 'package:SurgeryPrepa/services/secure_token_service.dart';

class AuthRepository {
  final NetworkApiService _service;
  final SecureTokenService _tokenService;

  AuthRepository([NetworkApiService? service, SecureTokenService? tokenService])
      : _service = service ?? NetworkApiService(),
        _tokenService = tokenService ?? SecureTokenService();

  /// Register wrapper that returns the raw response data or throws on error.
  Future<dynamic> register(Map<String, dynamic> payload) async {
    final resp = await _service.post(ApiEndPoints.register(), payload);

    // If backend returns a token on register, persist it securely.
    await _extractAndSaveTokens(resp);

    return resp;
  }

  /// Login and persist token securely if present.
  Future<dynamic> login(Map<String, dynamic> payload) async {
    final resp = await _service.post(ApiEndPoints.login(), payload);

    await _extractAndSaveTokens(resp);

    return resp;
  }

  /// Get current user session using stored token.
  /// Includes retry with exponential backoff for transient failures.
  Future<dynamic> getMe({int retries = 2}) async {
    final token = await _tokenService.getValidToken(
      refreshCallback: _refreshTokenCallback,
    );
    if (token == null) {
      throw Exception('No auth token stored');
    }

    final headers = {'Authorization': 'Bearer $token'};

    for (int attempt = 0; attempt <= retries; attempt++) {
      try {
        return await _service.get(ApiEndPoints.me(), headers: headers);
      } catch (e) {
        final isLastAttempt = attempt == retries;
        final isRetryable = _isRetryableError(e);

        if (isLastAttempt || !isRetryable) {
          rethrow;
        }

        debugPrint('[AuthRepository] getMe attempt ${attempt + 1} failed, retrying...');
        await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
      }
    }
  }

  /// Update user profile
  Future<dynamic> updateProfile(Map<String, dynamic> payload) async {
    final token = await _tokenService.getValidToken(
      refreshCallback: _refreshTokenCallback,
    );
    if (token == null) {
      throw Exception('No auth token stored');
    }

    final headers = {'Authorization': 'Bearer $token'};
    return await _service.put(ApiEndPoints.updateProfile(), payload, headers: headers);
  }

  /// Refresh token callback for SecureTokenService.
  /// If the backend supports refresh tokens, this calls the refresh endpoint.
  Future<Map<String, dynamic>?> _refreshTokenCallback(String refreshToken) async {
    try {
      final resp = await _service.post(
        ApiEndPoints.refreshToken(),
        {'refreshToken': refreshToken},
      );
      if (resp is Map<String, dynamic>) {
        return resp['data'] is Map<String, dynamic>
            ? resp['data'] as Map<String, dynamic>
            : resp;
      }
      return null;
    } catch (e) {
      debugPrint('[AuthRepository] Refresh token API call failed: $e');
      return null;
    }
  }

  /// Extract and save tokens from API response.
  Future<void> _extractAndSaveTokens(dynamic resp) async {
    try {
      if (resp is Map) {
        final data = resp['data'];
        if (data is Map) {
          final accessToken = data['token']?.toString();
          final refreshToken = data['refreshToken']?.toString();

          if (accessToken != null && accessToken.isNotEmpty) {
            await _tokenService.saveTokens(
              accessToken: accessToken,
              refreshToken: refreshToken,
            );
            debugPrint('[AuthRepository] Tokens saved securely');
          }
        }
      }
    } catch (e) {
      debugPrint('[AuthRepository] Error saving tokens: $e');
    }
  }

  /// Determine if an error is transient and worth retrying.
  bool _isRetryableError(dynamic error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('timeout') ||
        msg.contains('connection') ||
        msg.contains('network') ||
        msg.contains('socket') ||
        msg.contains('fetchdata');
  }

  /// Clear stored tokens (call on logout).
  Future<void> clearTokens() async {
    await _tokenService.clearTokens();
  }

  /// Check if user has a stored token.
  Future<bool> hasToken() async {
    return await _tokenService.hasToken();
  }
}
