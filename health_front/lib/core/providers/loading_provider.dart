import 'package:flutter/material.dart';

/// Loading state provider for managing global loading indicators
class LoadingProvider extends ChangeNotifier {
  final Map<String, bool> _loadingStates = {};
  
  /// Check if any loading is in progress
  bool get isLoading => _loadingStates.values.any((value) => value);
  
  /// Check if a specific operation is loading
  bool isLoadingOperation(String operationId) {
    return _loadingStates[operationId] ?? false;
  }
  
  /// Get all active operations
  List<String> get activeOperations {
    return _loadingStates.entries
        .where((e) => e.value)
        .map((e) => e.key)
        .toList();
  }
  
  /// Start loading for a specific operation
  void startLoading(String operationId) {
    _loadingStates[operationId] = true;
    notifyListeners();
    debugPrint('⏳ Loading started: $operationId');
  }
  
  /// Stop loading for a specific operation
  void stopLoading(String operationId) {
    _loadingStates[operationId] = false;
    notifyListeners();
    debugPrint('✅ Loading completed: $operationId');
  }
  
  /// Global loading start
  void startGlobalLoading() {
    startLoading('global');
  }
  
  /// Global loading stop
  void stopGlobalLoading() {
    stopLoading('global');
  }
  
  /// Clear all loading states
  void clearAll() {
    _loadingStates.clear();
    notifyListeners();
  }
  
  /// Wrapper function for async operations with automatic loading management
  Future<T> withLoading<T>(
    String operationId,
    Future<T> Function() operation,
  ) async {
    try {
      startLoading(operationId);
      final result = await operation();
      return result;
    } finally {
      stopLoading(operationId);
    }
  }
}
