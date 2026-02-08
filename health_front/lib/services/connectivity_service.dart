import 'package:flutter/material.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

/// Service to detect network connectivity status
class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();

  late InternetConnectionChecker _internetConnectionChecker;
  bool _hasConnection = true;

  ConnectivityService._internal();

  factory ConnectivityService() {
    return _instance;
  }

  /// Initialize connectivity service
  Future<void> initialize() async {
    try {
      _internetConnectionChecker = InternetConnectionChecker();

      // Check initial connectivity
      _hasConnection = await _internetConnectionChecker.hasConnection;
      debugPrint('✅ ConnectivityService initialized. Online: $_hasConnection');

      // Listen to connectivity changes
      _internetConnectionChecker.onStatusChange.listen((status) {
        _hasConnection = status == InternetConnectionStatus.connected;
        debugPrint('Connectivity changed: ${_hasConnection ? 'ONLINE' : 'OFFLINE'}');
      });
    } catch (e) {
      debugPrint('❌ Error initializing ConnectivityService: $e');
      _hasConnection = true; // Assume online on error
    }
  }

  /// Check if device is currently online
  bool get isOnline => _hasConnection;

  /// Check if device is offline
  bool get isOffline => !_hasConnection;

  /// Force check connectivity (useful for retries)
  Future<bool> checkConnectivity() async {
    try {
      _hasConnection = await _internetConnectionChecker.hasConnection;
      debugPrint('Manual connectivity check: ${_hasConnection ? 'ONLINE' : 'OFFLINE'}');
      return _hasConnection;
    } catch (e) {
      debugPrint('Error checking connectivity: $e');
      return _hasConnection;
    }
  }

  /// Get stream of connectivity changes
  Stream<InternetConnectionStatus> get connectionStatusStream =>
      _internetConnectionChecker.onStatusChange;
}
