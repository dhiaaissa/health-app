import 'package:SurgeryPrepa/features/auth/presentation/providers/auth_provider.dart';
import 'package:SurgeryPrepa/features/auth/presentation/view_models/login_view_model.dart';
import 'package:SurgeryPrepa/features/auth/presentation/view_models/register_view_model.dart';
import 'package:SurgeryPrepa/features/auth/presentation/views/login_screen.dart';
import 'package:SurgeryPrepa/features/chatbot/presentation/providers/chatbot_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/providers/conversation_provider.dart';
import 'package:SurgeryPrepa/features/chat/presentation/providers/chat_message_provider.dart';
import 'package:SurgeryPrepa/features/dashboard/presentation/views/home_screen.dart';
import 'package:SurgeryPrepa/features/medication/presentation/providers/medication_provider.dart';
import 'package:SurgeryPrepa/features/fasting/presentation/providers/fasting_provider.dart';
import 'package:SurgeryPrepa/features/onboarding/presentation/views/onboarding_screen.dart';
import 'package:SurgeryPrepa/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/error_handler_provider.dart';
import 'core/providers/loading_provider.dart';
import 'core/providers/connectivity_provider.dart';
import 'core/local_database/local_database_provider.dart';
import 'core/local_database/hive_service.dart';
import 'core/widgets/error_and_loading_widgets.dart';
import 'routes/route_manager.dart';
import 'services/connectivity_service.dart';

// Navigator key used for app-level navigation (used by the global FAB)
final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

/// Pending notification payload to handle deep link after auth gate resolves.
String? _pendingNotificationPayload;

/// Handle notification tap — stores payload for deep link handling
/// without resetting auth state.
void _handleNotificationTap(NotificationResponse response) {
  debugPrint('[Notification] Tapped - ID: ${response.id}, Payload: ${response.payload}');
  if (response.payload != null && response.payload!.isNotEmpty) {
    _pendingNotificationPayload = response.payload;

    // If app is already running with a navigator, handle deep link immediately
    final nav = appNavigatorKey.currentState;
    if (nav != null) {
      _processDeepLink(nav, response.payload!);
      _pendingNotificationPayload = null;
    }
    // Otherwise, AuthGate will process it once auth is resolved
  }
}

/// Process a deep link payload without affecting auth state.
void _processDeepLink(NavigatorState navigator, String payload) {
  debugPrint('[DeepLink] Processing: $payload');
  try {
    // Route based on payload content
    if (payload.contains('medication')) {
      navigator.pushNamed('/home');
    } else if (payload.contains('fasting')) {
      navigator.pushNamed('/home');
    } else if (payload.contains('chat')) {
      navigator.pushNamed('/conversations');
    } else {
      navigator.pushNamed('/home');
    }
  } catch (e) {
    debugPrint('[DeepLink] Error processing deep link: $e');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: ".env");

  // Initialize Phase 2: Local Database (Hive)
  await HiveService().initialize();

  // Initialize Phase 2: Connectivity Service
  await ConnectivityService().initialize();

  // Initialize LocalNotifications service (non-Firebase)
  // Uses a handler that does NOT reset auth state on notification tap
  await NotificationService().initialize(
    onNotificationTap: _handleNotificationTap,
  );

  // Check if app was launched by tapping a notification (cold start)
  final launchNotification = await NotificationService().getAppLaunchNotification();
  if (launchNotification != null && launchNotification.payload != null) {
    _pendingNotificationPayload = launchNotification.payload;
    debugPrint('[Main] App launched from notification: ${launchNotification.payload}');
  }

  // Verify notification setup in debug mode
  assert(() {
    NotificationService().verifyNotificationSetup();
    return true;
  }());

  // Initialize date formatting for French locale
  await initializeDateFormatting('fr_FR', null);

  runApp(
    MultiProvider(
      providers: [
        // Core providers (Phase 1)
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ErrorHandlerProvider()),
        ChangeNotifierProvider(create: (_) => LoadingProvider()),
        // Phase 2 providers
        ChangeNotifierProvider(
          create: (_) {
            final provider = ConnectivityProvider();
            provider.initialize();
            return provider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final provider = LocalDatabaseProvider();
            provider.initialize();
            return provider;
          },
        ),
        // Feature providers
        ChangeNotifierProvider(create: (_) => RegisterViewModel()),
        ChangeNotifierProvider(create: (_) => LoginViewModel()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MedicationProvider()),
        ChangeNotifierProvider(create: (_) => ChatbotProvider()),
        ChangeNotifierProvider(create: (_) => ConversationProvider()),
        ChangeNotifierProvider(create: (_) => ChatMessageProvider()),
        ChangeNotifierProvider(create: (_) => FastingProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'SurgeryPrepa',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const AuthGate(),
          navigatorKey: appNavigatorKey,
          onGenerateRoute: RouteManager.generateRoute,
          builder: (context, child) {
            return GlobalErrorDisplay(
              child: GlobalLoadingOverlay(
                child: child!,
              ),
            );
          },
        );
      },
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checking = true;
  bool _seenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _loadSeen();
  }

  Future<void> _loadSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool('seenOnboarding') ?? false;
      if (mounted) {
        setState(() {
          _seenOnboarding = seen;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _seenOnboarding = false);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (_checking || auth.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Handle pending notification deep link after auth is resolved
    if (auth.isAuthenticated && _pendingNotificationPayload != null) {
      final payload = _pendingNotificationPayload!;
      _pendingNotificationPayload = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final nav = appNavigatorKey.currentState;
        if (nav != null) {
          _processDeepLink(nav, payload);
        }
      });
    }

    if (auth.isAuthenticated) {
      return const HomeScreen();
    }

    if (_seenOnboarding) {
      return LoginScreen();
    }

    return const OnboardingScreen();
  }
}
