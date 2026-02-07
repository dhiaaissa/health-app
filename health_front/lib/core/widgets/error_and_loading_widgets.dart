import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:SurgeryPrepa/core/providers/error_handler_provider.dart';
import 'package:SurgeryPrepa/core/providers/loading_provider.dart';

/// Global error display widget
class GlobalErrorDisplay extends StatelessWidget {
  final Widget child;
  
  const GlobalErrorDisplay({
    Key? key,
    required this.child,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Consumer<ErrorHandlerProvider>(
      builder: (context, errorProvider, _) {
        if (errorProvider.currentError != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _showErrorSnackBar(context, errorProvider);
          });
        }
        return child;
      },
    );
  }
  
  void _showErrorSnackBar(
    BuildContext context,
    ErrorHandlerProvider errorProvider,
  ) {
    final error = errorProvider.currentError!;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              error.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              error.message,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        backgroundColor: Colors.red.shade600,
        duration: Duration(seconds: error.onRetry != null ? 6 : 4),
        action: error.onRetry != null
            ? SnackBarAction(
                label: 'Réessayer',
                textColor: Colors.white,
                onPressed: () {
                  error.onRetry?.call();
                  errorProvider.clearError();
                },
              )
            : null,
        onVisible: () {
          // Auto-close after duration
          Future.delayed(
            Duration(seconds: error.onRetry != null ? 6 : 4),
            () => errorProvider.clearError(),
          );
        },
      ),
    );
  }
}

/// Global loading overlay widget
class GlobalLoadingOverlay extends StatelessWidget {
  final Widget child;
  
  const GlobalLoadingOverlay({
    Key? key,
    required this.child,
  }) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return Consumer<LoadingProvider>(
      builder: (context, loadingProvider, _) {
        return Stack(
          children: [
            child,
            if (loadingProvider.isLoading)
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
