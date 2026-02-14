import 'package:SurgeryPrepa/features/auth/data/auth_repository.dart';
import 'package:SurgeryPrepa/services/secure_token_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:SurgeryPrepa/features/chat/data/socket_service.dart';

const String _kAuthTokenKey = 'auth_token';

/// AuthProvider with robust session persistence, lifecycle-aware token
/// management, token migration, and retry logic for transient failures.
class AuthProvider extends ChangeNotifier with WidgetsBindingObserver {
  final AuthRepository _repo;
  final SecureTokenService _tokenService;

  bool _loading = false;
  bool _initialized = false;
  dynamic _user;
  String _error = '';

  AuthProvider([AuthRepository? repo, SecureTokenService? tokenService])
      : _repo = repo ?? AuthRepository(),
        _tokenService = tokenService ?? SecureTokenService() {
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  bool get loading => _loading;
  dynamic get user => _user;
  bool get isAuthenticated => _user != null;
  String get error => _error;
  bool get initialized => _initialized;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('[AuthProvider] App resumed — restoring session');
      _restoreSession();
    }
  }

  /// Initial auth check on startup. Migrates tokens from SharedPreferences
  /// to secure storage on first run, then validates the session.
  Future<void> _init() async {
    _loading = true;
    notifyListeners();

    try {
      // One-time migration from SharedPreferences to secure storage
      await _migrateTokensIfNeeded();

      // Check if we have a stored token
      final hasToken = await _tokenService.hasToken();
      if (hasToken) {
        await _fetchUserWithRetry();
      } else {
        debugPrint('[AuthProvider] No stored token found');
      }
    } catch (e) {
      debugPrint('[AuthProvider] Init error: $e');
      // Don't clear the user on transient errors during init
      // Only clear if we're certain the token is invalid (401/403)
      if (_isAuthError(e)) {
        debugPrint('[AuthProvider] Auth error during init — clearing session');
        _user = null;
        await _tokenService.clearTokens();
      }
      // For network/timeout errors, keep user as null but don't clear tokens
      // User will re-authenticate on next successful network
    } finally {
      _loading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  /// Restore session silently when app resumes from background.
  /// Does NOT trigger loading state to avoid UI flicker.
  Future<void> _restoreSession() async {
    if (_user != null) {
      // Session is active, just verify silently in background
      try {
        final resp = await _repo.getMe();
        final newUser = _extractUser(resp);
        if (newUser != null) {
          _user = newUser;
          notifyListeners();
        }
        debugPrint('[AuthProvider] Session verified on resume');
      } catch (e) {
        if (_isAuthError(e)) {
          debugPrint('[AuthProvider] Session invalid on resume (auth error)');
          _user = null;
          await _tokenService.clearTokens();
          notifyListeners();
        } else {
          // Network error — keep existing session, don't log out
          debugPrint('[AuthProvider] Network error on resume — keeping session');
        }
      }
      return;
    }

    // No active user but might have a stored token
    final hasToken = await _tokenService.hasToken();
    if (hasToken) {
      try {
        await _fetchUserWithRetry();
        notifyListeners();
      } catch (e) {
        debugPrint('[AuthProvider] Resume restore failed: $e');
        if (_isAuthError(e)) {
          await _tokenService.clearTokens();
        }
      }
    }
  }

  /// Migrate tokens from old SharedPreferences storage to secure storage.
  Future<void> _migrateTokensIfNeeded() async {
    try {
      final migrated = await _tokenService.isMigrated();
      if (migrated) return;

      final prefs = await SharedPreferences.getInstance();
      final oldToken = prefs.getString(_kAuthTokenKey);

      if (oldToken != null && oldToken.isNotEmpty) {
        final existing = await _tokenService.getAccessToken();
        if (existing == null || existing.isEmpty) {
          await _tokenService.saveAccessToken(oldToken);
          debugPrint('[AuthProvider] Migrated token from SharedPreferences to secure storage');
        }
        await prefs.remove(_kAuthTokenKey);
      }

      await _tokenService.markMigrated();
    } catch (e) {
      debugPrint('[AuthProvider] Token migration error: $e');
    }
  }

  /// Fetch user profile with retry logic for transient failures.
  Future<void> _fetchUserWithRetry({int maxRetries = 2}) async {
    for (int attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final resp = await _repo.getMe();
        final userData = _extractUser(resp);
        if (userData != null) {
          _user = userData;
          debugPrint('[AuthProvider] User session restored (attempt ${attempt + 1})');
          return;
        }
      } catch (e) {
        final isLast = attempt == maxRetries;

        if (_isAuthError(e)) {
          // 401/403 means token is invalid — don't retry
          rethrow;
        }

        if (isLast) {
          debugPrint('[AuthProvider] All retry attempts exhausted');
          rethrow;
        }

        debugPrint('[AuthProvider] getMe attempt ${attempt + 1} failed: $e — retrying...');
        await Future.delayed(Duration(milliseconds: 800 * (attempt + 1)));
      }
    }
  }

  Future<bool> login(Map<String, dynamic> payload) async {
    _loading = true;
    _user = null;
    _error = '';
    notifyListeners();
    try {
      await _repo.login(payload);
      final resp = await _repo.getMe();
      final userData = _extractUser(resp);
      if (userData != null) {
        _user = userData;
      }
      debugPrint('[AuthProvider] Login successful');
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('[AuthProvider] Login error: $_error');
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updateData) async {
    _loading = true;
    _error = '';
    notifyListeners();
    try {
      final resp = await _repo.updateProfile(updateData);

      if (resp is Map && resp['data'] != null) {
        _user = resp['data'];
        notifyListeners();
        return true;
      } else if (resp is Map && resp['success'] == true) {
        // If response doesn't have data, re-fetch user
        await _fetchUserWithRetry();
        notifyListeners();
        return true;
      }

      _error = 'Échec de la mise à jour du profil';
      return false;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      // Clear secure tokens
      await _tokenService.clearTokens();

      // Also clear any legacy SharedPreferences token
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_kAuthTokenKey);
      } catch (_) {}

      // Disconnect socket on logout
      SocketService().disconnect();
    } catch (e) {
      debugPrint('[AuthProvider] Logout cleanup error: $e');
    }
    _user = null;
    _error = '';
    notifyListeners();
    debugPrint('[AuthProvider] Logged out');
  }

  /// Extract user data from API response.
  dynamic _extractUser(dynamic resp) {
    if (resp is Map && resp['data'] != null) {
      return resp['data'];
    }
    return resp;
  }

  /// Check if an error indicates an authentication/authorization failure
  /// (as opposed to a transient network error that shouldn't cause logout).
  bool _isAuthError(dynamic error) {
    final msg = error.toString().toLowerCase();
    return msg.contains('unauthorized') ||
        msg.contains('401') ||
        msg.contains('403') ||
        msg.contains('forbidden') ||
        msg.contains('no auth token') ||
        msg.contains('invalid token') ||
        msg.contains('token expired');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tokenService.dispose();
    super.dispose();
  }
}

