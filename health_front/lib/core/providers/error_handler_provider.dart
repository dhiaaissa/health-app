import 'package:flutter/material.dart';

/// Model for error information
class AppError {
  final String title;
  final String message;
  final String? code;
  final VoidCallback? onRetry;
  final DateTime timestamp;
  
  AppError({
    required this.title,
    required this.message,
    this.code,
    this.onRetry,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

/// Global error handler provider
class ErrorHandlerProvider extends ChangeNotifier {
  AppError? _currentError;
  final List<AppError> _errorHistory = [];
  
  AppError? get currentError => _currentError;
  List<AppError> get errorHistory => List.unmodifiable(_errorHistory);
  
  /// Show an error
  void showError({
    required String title,
    required String message,
    String? code,
    VoidCallback? onRetry,
  }) {
    _currentError = AppError(
      title: title,
      message: message,
      code: code,
      onRetry: onRetry,
    );
    _errorHistory.add(_currentError!);
    
    // Keep only last 50 errors
    if (_errorHistory.length > 50) {
      _errorHistory.removeAt(0);
    }
    
    notifyListeners();
    debugPrint('❌ Error: $title - $message');
  }
  
  /// Clear current error
  void clearError() {
    _currentError = null;
    notifyListeners();
  }
  
  /// Handle network errors
  void handleNetworkError({
    String title = 'Erreur de connexion',
    String message = 'Vérifiez votre connexion internet',
    VoidCallback? onRetry,
  }) {
    showError(
      title: title,
      message: message,
      code: 'NETWORK_ERROR',
      onRetry: onRetry,
    );
  }
  
  /// Handle server errors
  void handleServerError({
    required int statusCode,
    String? responseBody,
    VoidCallback? onRetry,
  }) {
    final message = _parseServerError(statusCode, responseBody);
    showError(
      title: 'Erreur serveur',
      message: message,
      code: 'SERVER_ERROR_$statusCode',
      onRetry: onRetry,
    );
  }
  
  /// Handle validation errors
  void handleValidationError({
    required String message,
    String? field,
  }) {
    showError(
      title: 'Erreur de validation',
      message: message,
      code: field != null ? 'VALIDATION_ERROR_$field' : 'VALIDATION_ERROR',
    );
  }
  
  /// Handle generic errors
  void handleGenericError({
    required String message,
    VoidCallback? onRetry,
  }) {
    showError(
      title: 'Une erreur est survenue',
      message: message,
      code: 'GENERIC_ERROR',
      onRetry: onRetry,
    );
  }
  
  /// Parse server error to user-friendly message
  String _parseServerError(int statusCode, String? responseBody) {
    switch (statusCode) {
      case 400:
        return 'Demande invalide. Vérifiez vos données.';
      case 401:
        return 'Authentification requise. Veuillez vous reconnecter.';
      case 403:
        return 'Accès refusé. Vous n\'avez pas les permissions.';
      case 404:
        return 'Ressource non trouvée.';
      case 500:
        return 'Erreur serveur. Veuillez réessayer plus tard.';
      case 503:
        return 'Service indisponible. Veuillez réessayer plus tard.';
      default:
        return 'Une erreur serveur est survenue (Code: $statusCode)';
    }
  }
  
  /// Clear error history
  void clearHistory() {
    _errorHistory.clear();
  }
}
