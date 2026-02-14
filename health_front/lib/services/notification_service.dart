import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'notification_permission_handler.dart';

// Visible for testing: allows tests to override the notifications plugin
import 'package:flutter/foundation.dart' show visibleForTesting;

/// Top-level handler for background notification responses.
/// Must be a top-level function (not inside a class) for flutter_local_notifications
/// to call it from a background isolate.
@pragma('vm:entry-point')
void _onBackgroundNotificationResponse(NotificationResponse response) {
  debugPrint('[Notification] Background response - ID: ${response.id}, Payload: ${response.payload}');
}

/// Notification service using flutter_local_notifications
/// Handles local and scheduled notifications for medications and fasting
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  /// Allow overriding the plugin for testing
  @visibleForTesting
  static set notificationsPlugin(FlutterLocalNotificationsPlugin plugin) {
    _notificationsPlugin = plugin;
  }

  /// Expose pending notifications getter for testing
  FlutterLocalNotificationsPlugin get plugin => _notificationsPlugin;

  /// Whether the service has been initialized
  bool _initialized = false;
  bool get isInitialized => _initialized;

  /// Whether exact alarms are available on this device
  bool _exactAlarmsAvailable = true;

  /// Store the tap callback for re-initialization
  Function(NotificationResponse)? _onNotificationTap;

  NotificationService._internal();

  factory NotificationService() {
    return _instance;
  }

  // Notification channel IDs
  static const String medicationChannelId = 'medication_reminders';
  static const String fastingChannelId = 'fasting_reminders';
  static const String urgentChannelId = 'urgent_alerts';
  
  // Backward compatibility
  static const String medicationChannelKey = 'medication_reminders';
  static const String fastingChannelKey = 'fasting_reminders';
  static const String urgentChannelKey = 'urgent_alerts';

  // ── Notification ID Namespace ──
  // Each feature gets an isolated range so IDs never collide.
  // Medication:  200,000 – 299,999
  // Fasting:     300,000 – 399,999
  // Reserved:    400,000+
  static const int medicationIdBase = 200000;
  static const int fastingIdBase    = 300000;

  /// Initialize notification service
  /// Must be called in main.dart before runApp()
  Future<void> initialize({
    required Function(NotificationResponse) onNotificationTap,
  }) async {
    try {
      _onNotificationTap = onNotificationTap;

      // Initialize timezone database
      tz_data.initializeTimeZones();

      // Set local timezone based on device's UTC offset
      _setLocalTimezone();

      // Android setup
      const AndroidInitializationSettings android =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS setup
      const DarwinInitializationSettings ios = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
        onDidReceiveLocalNotification: _onDidReceiveLocalNotification,
      );

      // General setup
      final InitializationSettings settings = InitializationSettings(
        android: android,
        iOS: ios,
      );

      // Initialize plugin with both foreground and background handlers
      await _notificationsPlugin.initialize(
        settings,
        onDidReceiveNotificationResponse: onNotificationTap,
        onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
      );

      // Create notification channels (Android)
      await _createNotificationChannels();

      // Request permissions
      await _requestPermissions();

      // Check exact alarm capability
      await _checkExactAlarmCapability();

      _initialized = true;
      debugPrint('✅ NotificationService initialized successfully (exactAlarms=$_exactAlarmsAvailable)');
    } catch (e) {
      debugPrint('❌ Error initializing NotificationService: $e');
    }
  }

  /// Check if the app was launched by tapping a notification.
  /// Call this after initialize() from main.dart to handle cold-start notifications.
  Future<NotificationResponse?> getAppLaunchNotification() async {
    try {
      final details = await _notificationsPlugin.getNotificationAppLaunchDetails();
      if (details != null && details.didNotificationLaunchApp && details.notificationResponse != null) {
        debugPrint('[Notification] App launched from notification: ${details.notificationResponse!.payload}');
        return details.notificationResponse;
      }
    } catch (e) {
      debugPrint('❌ Error checking launch notification: $e');
    }
    return null;
  }

  /// Ensure the service is initialized before performing operations.
  /// Attempts re-initialization if needed.
  Future<bool> _ensureInitialized() async {
    if (_initialized) return true;

    debugPrint('⚠️ NotificationService not initialized, attempting re-initialization...');
    if (_onNotificationTap != null) {
      await initialize(onNotificationTap: _onNotificationTap!);
    } else {
      // Fallback: initialize with a no-op handler so notifications can at least be scheduled
      await initialize(onNotificationTap: (_) {});
    }
    return _initialized;
  }

  /// Check if exact alarms are available (Android 12+)
  Future<void> _checkExactAlarmCapability() async {
    try {
      final android = _notificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final canSchedule = await android.canScheduleExactNotifications();
        _exactAlarmsAvailable = canSchedule ?? true;
        debugPrint('🔔 Exact alarms available: $_exactAlarmsAvailable');
        if (!_exactAlarmsAvailable) {
          debugPrint('⚠️ Exact alarm permission not granted — requesting...');
          await android.requestExactAlarmsPermission();
          // Re-check after request
          _exactAlarmsAvailable = await android.canScheduleExactNotifications() ?? false;
          debugPrint('🔔 Exact alarms after request: $_exactAlarmsAvailable');
        }
      }
    } catch (e) {
      debugPrint('⚠️ Error checking exact alarm capability: $e');
      _exactAlarmsAvailable = true; // Assume available on error
    }
  }

  /// Verify that notifications are properly set up and return diagnostic info
  Future<Map<String, dynamic>> verifyNotificationSetup() async {
    final result = <String, dynamic>{
      'initialized': _initialized,
      'exactAlarmsAvailable': _exactAlarmsAvailable,
    };
    try {
      result['permissionGranted'] = await NotificationPermissionHandler.isNotificationPermissionGranted();
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      result['pendingCount'] = pending.length;
      result['pendingIds'] = pending.map((n) => n.id).toList();
    } catch (e) {
      result['error'] = e.toString();
    }
    debugPrint('🔔 Notification setup: $result');
    return result;
  }

  /// Set the local timezone based on the device's current UTC offset.
  /// This is critical — without it, tz.local defaults to UTC and all
  /// scheduled notifications fire at the wrong time.
  void _setLocalTimezone() {
    try {
      final now = DateTime.now();
      final offsetInHours = now.timeZoneOffset.inHours;
      final offsetMinutes = now.timeZoneOffset.inMinutes % 60;

      // Try to find a matching timezone from the timezone database
      // First, try common timezone names based on offset
      String? timezoneName;
      
      // Map common offsets to timezone names
      final offsetMap = {
        1: 'Europe/Paris',      // CET (UTC+1) — matches your locale
        2: 'Europe/Helsinki',   // EET (UTC+2)
        0: 'Europe/London',     // GMT (UTC+0)
        -5: 'America/New_York', // EST (UTC-5)
        -6: 'America/Chicago',  // CST (UTC-6)
        -7: 'America/Denver',   // MST (UTC-7)
        -8: 'America/Los_Angeles', // PST (UTC-8)
        3: 'Europe/Moscow',     // MSK (UTC+3)
        5: 'Asia/Karachi',      // PKT (UTC+5)
        8: 'Asia/Shanghai',     // CST (UTC+8)
        9: 'Asia/Tokyo',        // JST (UTC+9)
      };

      timezoneName = offsetMap[offsetInHours];

      if (timezoneName != null) {
        tz.setLocalLocation(tz.getLocation(timezoneName));
        debugPrint('✅ Timezone set to: $timezoneName (UTC+$offsetInHours:${offsetMinutes.toString().padLeft(2, "0")})');
      } else {
        // Fallback: create a fixed-offset location
        // Search all locations for one matching the offset
        final locations = tz.timeZoneDatabase.locations;
        for (final entry in locations.entries) {
          final location = entry.value;
          final tzOffset = location.currentTimeZone.offset ~/ 1000 ~/ 3600;
          if (tzOffset == offsetInHours) {
            tz.setLocalLocation(location);
            debugPrint('✅ Timezone set to: ${entry.key} (matched by offset UTC+$offsetInHours)');
            return;
          }
        }
        // Ultimate fallback: use UTC
        debugPrint('⚠️ Could not find timezone for offset UTC+$offsetInHours, using UTC');
      }
    } catch (e) {
      debugPrint('⚠️ Error setting timezone: $e — scheduled notifications may fire at wrong times');
    }
  }

  /// Request notification permissions
  Future<void> _requestPermissions() async {
    try {
      // Use NotificationPermissionHandler for proper permission management
      final granted = await NotificationPermissionHandler.requestNotificationPermission();
      
      if (!granted) {
        debugPrint('⚠️ Notification permission denied by user');
      } else {
        debugPrint('✅ Notification permission granted');
      }

      // Request exact alarm permission for Android 12+ (needed for scheduled notifications)
      final android = _notificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        await android.requestExactAlarmsPermission();
        await android.requestNotificationsPermission();
        debugPrint('✅ Android exact alarm & notification permissions requested');
      }
      
      // Also request iOS specific permissions
      final ios = _notificationsPlugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

      if (ios != null) {
        await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        debugPrint('✅ iOS notification permissions requested');
      }
    } catch (e) {
      debugPrint('Error requesting permissions: $e');
    }
  }

  /// Create notification channels (Android 8.0+)
  Future<void> _createNotificationChannels() async {
    try {
      // Medication reminders channel
      const AndroidNotificationChannel medicationChannel =
          AndroidNotificationChannel(
        medicationChannelId,
        'Medication Reminders',
        description: 'Notifications for medication schedules',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      // Fasting reminders channel
      const AndroidNotificationChannel fastingChannel =
          AndroidNotificationChannel(
        fastingChannelId,
        'Fasting Reminders',
        description: 'Notifications for fasting procedures',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      // Urgent alerts channel
      const AndroidNotificationChannel urgentChannel =
          AndroidNotificationChannel(
        urgentChannelId,
        'Urgent Alerts',
        description: 'Critical alerts for the app',
        importance: Importance.max,
        enableVibration: true,
        playSound: true,
      );

      // Create channels
      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(medicationChannel);

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(fastingChannel);

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(urgentChannel);

      debugPrint('✅ Notification channels created');
    } catch (e) {
      debugPrint('Error creating notification channels: $e');
    }
  }

  /// Show instant local notification
  /// Returns true if notification was shown successfully.
  Future<bool> showNotification({
    required int id,
    required String title,
    required String body,
    String? summary,
    String channelId = medicationChannelId,
    String? payload,
    String? largeIcon,
  }) async {
    try {
      if (!await _ensureInitialized()) {
        debugPrint('❌ Cannot show notification — service not initialized');
        return false;
      }

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        channelId,
        _getChannelName(channelId),
        channelDescription: _getChannelDescription(channelId),
        importance: _getChannelImportance(channelId),
        priority: Priority.high,
        ticker: title,
        playSound: true,
        enableVibration: true,
        icon: '@mipmap/ic_launcher',
        largeIcon: largeIcon != null
            ? FilePathAndroidBitmap(largeIcon)
            : null,
      );

      const DarwinNotificationDetails iosDetails =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(
        id,
        title,
        body,
        details,
        payload: payload,
      );

      debugPrint(
          '🔔 Notification shown: $title - $body');
      return true;
    } catch (e) {
      debugPrint('❌ Error showing notification: $e');
      return false;
    }
  }

  /// Schedule a one-time notification
  /// Returns true if notification was scheduled successfully.
  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String channelId = medicationChannelId,
    String? payload,
  }) async {
    try {
      if (!await _ensureInitialized()) {
        debugPrint('❌ Cannot schedule notification — service not initialized');
        return false;
      }

      // Ensure scheduled date is in the future
      if (scheduledDate.isBefore(DateTime.now())) {
        debugPrint(
            '⚠️ Scheduled date is in the past. Showing notification immediately.');
        return showNotification(
          id: id,
          title: title,
          body: body,
          channelId: channelId,
          payload: payload,
        );
      }

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        channelId,
        _getChannelName(channelId),
        channelDescription: _getChannelDescription(channelId),
        importance: _getChannelImportance(channelId),
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const DarwinNotificationDetails iosDetails =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        payload: payload,
        androidScheduleMode: _exactAlarmsAvailable
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      debugPrint(
          '⏰ Notification scheduled for $scheduledDate (exact=$_exactAlarmsAvailable)');
      return true;
    } catch (e) {
      debugPrint('❌ Error scheduling notification: $e');
      // Fallback: try with inexact scheduling if exact failed
      if (_exactAlarmsAvailable) {
        debugPrint('🔄 Retrying with inexact scheduling...');
        try {
          _exactAlarmsAvailable = false;
          final AndroidNotificationDetails retryAndroidDetails =
              AndroidNotificationDetails(
            channelId,
            _getChannelName(channelId),
            channelDescription: _getChannelDescription(channelId),
            importance: _getChannelImportance(channelId),
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
          );
          const DarwinNotificationDetails retryIosDetails =
              DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          );
          final NotificationDetails retryDetails = NotificationDetails(
            android: retryAndroidDetails,
            iOS: retryIosDetails,
          );
          await _notificationsPlugin.zonedSchedule(
            id,
            title,
            body,
            tz.TZDateTime.from(scheduledDate, tz.local),
            retryDetails,
            payload: payload,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
          debugPrint('✅ Notification scheduled with inexact mode');
          return true;
        } catch (retryError) {
          debugPrint('❌ Fallback scheduling also failed: $retryError');
          return false;
        }
      }
      return false;
    }
  }

  /// Schedule a recurring daily notification
  /// Returns true if notification was scheduled successfully.
  Future<bool> scheduleDailyNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    String channelId = medicationChannelId,
    String? payload,
  }) async {
    try {
      if (!await _ensureInitialized()) {
        debugPrint('❌ Cannot schedule daily notification — service not initialized');
        return false;
      }

      final now = DateTime.now();
      var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);

      // If time has passed today, schedule for tomorrow
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }

      final AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        channelId,
        _getChannelName(channelId),
        channelDescription: _getChannelDescription(channelId),
        importance: _getChannelImportance(channelId),
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      );

      const DarwinNotificationDetails iosDetails =
          DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        payload: payload,
        androidScheduleMode: _exactAlarmsAvailable
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      debugPrint(
          '📅 Daily notification scheduled for ${time.hour}:${time.minute} (exact=$_exactAlarmsAvailable)');
      return true;
    } catch (e) {
      debugPrint('❌ Error scheduling daily notification: $e');
      // Fallback to inexact scheduling
      if (_exactAlarmsAvailable) {
        try {
          _exactAlarmsAvailable = false;
          return scheduleDailyNotification(
            id: id, title: title, body: body, time: time,
            channelId: channelId, payload: payload,
          );
        } catch (retryError) {
          debugPrint('❌ Fallback daily scheduling also failed: $retryError');
        }
      }
      return false;
    }
  }

  /// Schedule a notification for specific days of the week
  /// Returns true if all notifications were scheduled successfully.
  Future<bool> scheduleWeeklyNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    required List<int> daysOfWeek, // 1=Monday, 7=Sunday
    String channelId = medicationChannelId,
    String? payload,
  }) async {
    try {
      if (!await _ensureInitialized()) {
        debugPrint('❌ Cannot schedule weekly notification — service not initialized');
        return false;
      }

      final now = DateTime.now();
      
      // Schedule for each day of the week
      for (int i = 0; i < daysOfWeek.length; i++) {
        final dayOfWeek = daysOfWeek[i];
        var scheduledDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);

        // Calculate days until target day of week
        var daysUntilTarget = (dayOfWeek - scheduledDate.weekday) % 7;
        if (daysUntilTarget == 0 && scheduledDate.isBefore(now)) {
          daysUntilTarget = 7;
        }

        scheduledDate = scheduledDate.add(Duration(days: daysUntilTarget));

        final AndroidNotificationDetails androidDetails =
            AndroidNotificationDetails(
          channelId,
          _getChannelName(channelId),
          channelDescription: _getChannelDescription(channelId),
          importance: _getChannelImportance(channelId),
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
        );

        const DarwinNotificationDetails iosDetails =
            DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        final NotificationDetails details = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        await _notificationsPlugin.zonedSchedule(
          id + i,
          title,
          body,
          tz.TZDateTime.from(scheduledDate, tz.local),
          details,
          payload: payload,
          androidScheduleMode: _exactAlarmsAvailable
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }

      debugPrint(
          '📅 Weekly notification scheduled for days: $daysOfWeek at ${time.hour}:${time.minute} (exact=$_exactAlarmsAvailable)');
      return true;
    } catch (e) {
      debugPrint('❌ Error scheduling weekly notification: $e');
      // Fallback to inexact scheduling
      if (_exactAlarmsAvailable) {
        try {
          _exactAlarmsAvailable = false;
          return scheduleWeeklyNotification(
            id: id, title: title, body: body, time: time,
            daysOfWeek: daysOfWeek, channelId: channelId, payload: payload,
          );
        } catch (retryError) {
          debugPrint('❌ Fallback weekly scheduling also failed: $retryError');
        }
      }
      return false;
    }
  }

  /// Verify that a specific notification ID is in the pending list.
  /// Returns true if the notification exists, false otherwise.
  Future<bool> verifyScheduledNotification(int id) async {
    try {
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      final exists = pending.any((n) => n.id == id);
      debugPrint('🔍 Notification ID=$id pending: $exists');
      return exists;
    } catch (e) {
      debugPrint('❌ Error verifying notification $id: $e');
      return false;
    }
  }

  /// Log all pending notification IDs grouped by system.
  /// Useful for on-device debugging.
  Future<void> debugDumpPendingNotifications() async {
    try {
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      final medIds = pending.where((n) => n.id >= medicationIdBase && n.id < medicationIdBase + 100000).map((n) => n.id).toList();
      final fastIds = pending.where((n) => n.id >= fastingIdBase && n.id < fastingIdBase + 100000).map((n) => n.id).toList();
      final otherIds = pending.where((n) => n.id < medicationIdBase || n.id >= fastingIdBase + 100000).map((n) => n.id).toList();
      debugPrint('═══ Pending Notifications Dump ═══');
      debugPrint('  Total: ${pending.length}');
      debugPrint('  Medication (200K-300K): $medIds');
      debugPrint('  Fasting    (300K-400K): $fastIds');
      if (otherIds.isNotEmpty) debugPrint('  Other: $otherIds');
      debugPrint('══════════════════════════════════');
    } catch (e) {
      debugPrint('❌ Error dumping pending notifications: $e');
    }
  }

  /// Cancel a specific notification
  Future<void> cancelNotification(int id) async {
    try {
      await _notificationsPlugin.cancel(id);
      debugPrint('✅ Cancelled notification with ID: $id');
    } catch (e) {
      debugPrint('❌ Error cancelling notification: $e');
    }
  }

  /// Cancel all notifications
  Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
      debugPrint('✅ All notifications cancelled');
    } catch (e) {
      debugPrint('❌ Error cancelling all notifications: $e');
    }
  }

  /// Get list of pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      final pending = await _notificationsPlugin.pendingNotificationRequests();
      debugPrint('📋 Pending notifications: ${pending.length}');
      return pending;
    } catch (e) {
      debugPrint('❌ Error fetching pending notifications: $e');
      return [];
    }
  }

  /// Helper method to get channel name
  static String _getChannelName(String channelId) {
    switch (channelId) {
      case medicationChannelId:
        return 'Medication Reminders';
      case fastingChannelId:
        return 'Fasting Reminders';
      case urgentChannelId:
        return 'Urgent Alerts';
      default:
        return 'Notifications';
    }
  }

  /// Helper method to get channel description
  static String _getChannelDescription(String channelId) {
    switch (channelId) {
      case medicationChannelId:
        return 'Notifications for medication schedules';
      case fastingChannelId:
        return 'Notifications for fasting procedures';
      case urgentChannelId:
        return 'Critical alerts for the app';
      default:
        return 'General notifications';
    }
  }

  /// Helper method to get channel importance
  static Importance _getChannelImportance(String channelId) {
    switch (channelId) {
      case urgentChannelId:
        return Importance.max;
      case medicationChannelId:
      case fastingChannelId:
        return Importance.high;
      default:
        return Importance.defaultImportance;
    }
  }

  /// iOS callback for local notifications
  static void _onDidReceiveLocalNotification(
    int id,
    String? title,
    String? body,
    String? payload,
  ) {
    debugPrint(
        '📱 iOS notification received - ID: $id, Title: $title, Payload: $payload');
  }
}
