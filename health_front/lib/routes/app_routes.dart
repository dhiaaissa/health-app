import 'package:flutter/material.dart';

/// Named route constants for type-safe navigation
class Routes {
  // Auth routes
  static const String login = '/login';
  static const String register = '/register';

  // Dashboard/Main routes
  static const String home = '/home';
  static const String conversations = '/conversations';
  static const String selectUser = '/select-user';

  // Medication routes
  static const String addMedication = '/add-medication';
  static const String medicationList = '/medication-list';
  static const String editMedication = '/edit-medication';

  // Fasting routes
  static const String fastingInstructions = '/fasting-instructions';
  static const String fastingSchedule = '/fasting-schedule';
  static const String surgeryDetails = '/surgery-details';

  // Profile routes
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';

  // Chatbot route
  static const String chatbot = '/chatbot';
}

/// Navigation helper with type safety
class AppNavigator {
  /// Push to named route
  static Future<dynamic> to(String routeName, {Object? arguments}) async {
    // Get current context from navigator key
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      return Navigator.of(context).pushNamed(routeName, arguments: arguments);
    }
  }

  /// Push and replace route
  static Future<dynamic> offAll(String routeName, {Object? arguments}) async {
    final context = navigatorKey.currentState?.context;
    if (context != null) {
      return Navigator.of(context).pushNamedAndRemoveUntil(
        routeName,
        (route) => false,
        arguments: arguments,
      );
    }
  }

  /// Pop current route
  static void back<T extends Object?>([T? result]) {
    final navigator = navigatorKey.currentState;
    if (navigator?.canPop() ?? false) {
      navigator?.pop(result);
    }
  }

  /// Get navigator key (defined in main.dart)
  static GlobalKey<NavigatorState> get navigatorKey =>
      const AppNavigatorKeyProvider().key;
}

/// Provider for navigator key (would be imported from main.dart)
class AppNavigatorKeyProvider {
  const AppNavigatorKeyProvider();
  GlobalKey<NavigatorState> get key => GlobalKey<NavigatorState>();
}

// Make navigator key available globally
GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
