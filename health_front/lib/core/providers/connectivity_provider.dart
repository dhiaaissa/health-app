import 'package:flutter/foundation.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:SurgeryPrepa/services/connectivity_service.dart';

/// Provider to track network connectivity status across the app
class ConnectivityProvider extends ChangeNotifier {
  final ConnectivityService _connectivityService;
  bool _isOnline = true;

  ConnectivityProvider([ConnectivityService? connectivityService])
      : _connectivityService = connectivityService ?? ConnectivityService();

  bool get isOnline => _isOnline;
  bool get isOffline => !_isOnline;

  /// Initialize connectivity monitoring
  Future<void> initialize() async {
    try {
      await _connectivityService.initialize();
      _isOnline = _connectivityService.isOnline;

      // Listen to connectivity changes
      _connectivityService.connectionStatusStream.listen((status) {
        _isOnline = status == InternetConnectionStatus.connected;
        notifyListeners();
      });

      debugPrint('✅ ConnectivityProvider initialized. Status: ${_isOnline ? 'ONLINE' : 'OFFLINE'}');
    } catch (e) {
      debugPrint('❌ Error initializing ConnectivityProvider: $e');
    }
  }

  /// Force check connectivity
  Future<void> checkConnectivity() async {
    final wasOnline = _isOnline;
    _isOnline = await _connectivityService.checkConnectivity();

    // Only notify if status changed
    if (wasOnline != _isOnline) {
      debugPrint('🔄 Connectivity status changed: ${_isOnline ? 'ONLINE' : 'OFFLINE'}');
      notifyListeners();
    }
  }

  /// Show user-friendly connectivity message
  String get statusMessage {
    return _isOnline
        ? 'Connecté à Internet'
        : 'Mode hors ligne - Les données seront synchronisées une fois la connexion rétablie';
  }
}
