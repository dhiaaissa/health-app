import 'package:SurgeryPrepa/core/theme/enhanced_theme.dart';
import 'package:SurgeryPrepa/features/auth/presentation/views/login_screen.dart';
import 'package:SurgeryPrepa/features/auth/presentation/views/register_screen.dart';
import 'package:SurgeryPrepa/features/dashboard/presentation/views/home_screen.dart';
import 'package:SurgeryPrepa/features/chat/presentation/views/conversations_list_screen.dart';
import 'package:SurgeryPrepa/features/chat/presentation/views/user_selection_screen.dart';
import 'package:flutter/material.dart';

class RouteManager {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return _buildRoute(LoginScreen(), settings);
      case '/register':
        return _buildRoute(RegisterScreen(), settings);
      case '/home':
        return _buildRoute(HomeScreen(), settings);
      case '/conversations':
        return _buildRoute(const ConversationsListScreen(), settings);
      case '/select-user':
        return _buildRoute(const UserSelectionScreen(), settings);
      default:
        return _buildRoute(
          Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.explore_off_rounded, size: 64, color: AppColors.textTertiary),
                  const SizedBox(height: 16),
                  Text('Route introuvable', style: AppTextStyles.screenTitle),
                  const SizedBox(height: 8),
                  Text(
                    '"${settings.name}"',
                    style: AppTextStyles.body.copyWith(color: AppColors.textTertiary),
                  ),
                ],
              ),
            ),
          ),
          settings,
        );
    }
  }

  /// Builds a smooth fade + slide page route transition.
  static PageRouteBuilder _buildRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 350),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
