import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

/// Centralized, encrypted token storage with automatic refresh logic.
///
/// Replaces raw SharedPreferences token storage with flutter_secure_storage
/// and adds silent token refresh, race-condition prevention, and expiry checks.
class SecureTokenService {
  static final SecureTokenService _instance = SecureTokenService._internal();
  factory SecureTokenService() => _instance;
  SecureTokenService._internal();

  static const String _kAccessToken = 'secure_access_token';
  static const String _kRefreshToken = 'secure_refresh_token';
  static const String _kMigrated = 'tokens_migrated';

  // Buffer before actual expiry to trigger proactive refresh (5 minutes)
  static const Duration _refreshBuffer = Duration(minutes: 5);

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // Mutex to prevent race conditions during token refresh
  Completer<String?>? _refreshCompleter;
  Timer? _refreshTimer;

  /// Store access token securely.
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _kAccessToken, value: token);
    _scheduleRefresh(token);
    debugPrint('[SecureTokenService] Access token saved');
  }

  /// Store refresh token securely.
  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _kRefreshToken, value: token);
    debugPrint('[SecureTokenService] Refresh token saved');
  }

  /// Store both tokens at once (e.g., after login).
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await saveAccessToken(accessToken);
    if (refreshToken != null) {
      await saveRefreshToken(refreshToken);
    }
  }

  /// Read the stored access token. Returns null if not found.
  Future<String?> getAccessToken() async {
    return await _storage.read(key: _kAccessToken);
  }

  /// Read the stored refresh token. Returns null if not found.
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _kRefreshToken);
  }

  /// Check if migration from SharedPreferences has been done.
  Future<bool> isMigrated() async {
    final val = await _storage.read(key: _kMigrated);
    return val == 'true';
  }

  /// Mark migration as done.
  Future<void> markMigrated() async {
    await _storage.write(key: _kMigrated, value: 'true');
  }

  /// Get a valid access token, refreshing silently if needed.
  /// This is the primary method other services should call.
  ///
  /// Returns a valid token or null if no token / refresh fails.
  Future<String?> getValidToken({
    Future<Map<String, dynamic>?> Function(String refreshToken)? refreshCallback,
  }) async {
    // Prevent race conditions — if a refresh is already in progress, wait for it
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      debugPrint('[SecureTokenService] Waiting for in-progress token refresh...');
      return _refreshCompleter!.future;
    }

    final token = await getAccessToken();
    if (token == null) return null;

    // Check if token is expired or about to expire
    if (_isTokenExpiredOrExpiring(token)) {
      debugPrint('[SecureTokenService] Token expired or expiring soon, attempting refresh...');
      return _performRefresh(refreshCallback);
    }

    return token;
  }

  /// Check if a JWT is expired or will expire within the buffer window.
  bool _isTokenExpiredOrExpiring(String token) {
    try {
      final expiryDate = JwtDecoder.getExpirationDate(token);
      final now = DateTime.now();
      return expiryDate.isBefore(now.add(_refreshBuffer));
    } catch (e) {
      debugPrint('[SecureTokenService] Could not decode JWT expiry: $e');
      // If we can't decode, assume token is still valid (server will reject if not)
      return false;
    }
  }

  /// Check if token is actually expired (past expiry date).
  bool isTokenExpired(String token) {
    try {
      return JwtDecoder.isExpired(token);
    } catch (e) {
      return true;
    }
  }

  /// Get seconds until token expires. Returns 0 if expired or undecipherable.
  int getSecondsUntilExpiry(String token) {
    try {
      final expiryDate = JwtDecoder.getExpirationDate(token);
      final diff = expiryDate.difference(DateTime.now()).inSeconds;
      return diff > 0 ? diff : 0;
    } catch (_) {
      return 0;
    }
  }

  /// Schedule a proactive silent refresh before the token actually expires.
  void _scheduleRefresh(String token) {
    _refreshTimer?.cancel();
    try {
      final expiryDate = JwtDecoder.getExpirationDate(token);
      final refreshAt = expiryDate.subtract(_refreshBuffer);
      final delay = refreshAt.difference(DateTime.now());

      if (delay.isNegative) {
        debugPrint('[SecureTokenService] Token already past refresh window');
        return;
      }

      _refreshTimer = Timer(delay, () {
        debugPrint('[SecureTokenService] Proactive token refresh triggered');
        _performRefresh(null);
      });

      debugPrint('[SecureTokenService] Refresh scheduled in ${delay.inMinutes} minutes');
    } catch (e) {
      debugPrint('[SecureTokenService] Could not schedule refresh: $e');
    }
  }

  /// Perform token refresh with race-condition protection.
  Future<String?> _performRefresh(
    Future<Map<String, dynamic>?> Function(String refreshToken)? refreshCallback,
  ) async {
    // Already refreshing — wait for that result
    if (_refreshCompleter != null && !_refreshCompleter!.isCompleted) {
      return _refreshCompleter!.future;
    }

    _refreshCompleter = Completer<String?>();

    try {
      final refreshToken = await getRefreshToken();

      if (refreshToken == null || refreshCallback == null) {
        // No refresh token or callback — return current access token as-is
        final current = await getAccessToken();
        _refreshCompleter!.complete(current);
        return current;
      }

      final result = await refreshCallback(refreshToken);

      if (result != null) {
        final newAccess = result['accessToken'] ?? result['token'];
        final newRefresh = result['refreshToken'];

        if (newAccess != null) {
          await saveAccessToken(newAccess.toString());
          if (newRefresh != null) {
            await saveRefreshToken(newRefresh.toString());
          }
          debugPrint('[SecureTokenService] Token refresh successful');
          _refreshCompleter!.complete(newAccess.toString());
          return newAccess.toString();
        }
      }

      // Refresh failed — return current token; server will reject if truly expired
      final current = await getAccessToken();
      _refreshCompleter!.complete(current);
      return current;
    } catch (e) {
      debugPrint('[SecureTokenService] Token refresh error: $e');
      final current = await getAccessToken();
      _refreshCompleter!.complete(current);
      return current;
    } finally {
      // Reset for next refresh cycle
      _refreshCompleter = null;
    }
  }

  /// Clear all tokens (logout).
  Future<void> clearTokens() async {
    _refreshTimer?.cancel();
    _refreshTimer = null;
    await _storage.delete(key: _kAccessToken);
    await _storage.delete(key: _kRefreshToken);
    debugPrint('[SecureTokenService] All tokens cleared');
  }

  /// Check whether any token is stored.
  Future<bool> hasToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Dispose scheduled timers (call on app lifecycle end).
  void dispose() {
    _refreshTimer?.cancel();
    _refreshTimer = null;
  }
}
