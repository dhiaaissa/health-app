import 'package:flutter/material.dart';
import 'package:SurgeryPrepa/services/notification_service.dart';

/// Fasting Notification Helper
/// Schedules and manages all fasting-related notifications.
///
/// All notification IDs are namespaced under [NotificationService.fastingIdBase]
/// (300,000–399,999) to prevent collisions with medication or other notifications.

class FastingNotificationHelper {
  static final FastingNotificationHelper _instance =
      FastingNotificationHelper._internal();

  FastingNotificationHelper._internal();

  factory FastingNotificationHelper() {
    return _instance;
  }

  /// Tracks all scheduled notification IDs for targeted cancellation.
  /// Map key = original fastingId, value = set of scheduled notification IDs.
  final Map<int, Set<int>> _scheduledIds = {};

  // ── ID generation helpers (all within 300,000–399,999) ──
  //
  // Sub-ranges within [300000, 400000):
  //   Start:       300,000 – 309,999  (fid % 10000)
  //   Pre-surgery: 310,000 – 314,999  (fid % 1000 * 5 + i, i<5)
  //   End:         350,000 – 359,999  (fid % 10000)
  //   Daily:       360,000 – 379,999  (fid % 200 * 100 + day, day<100)
  //   Urgent:      390,000 – 399,999  (fid % 10000)
  static int _startId(int fastingId) =>
      NotificationService.fastingIdBase + (fastingId % 10000);

  static int _preSurgeryId(int fastingId, int index) =>
      NotificationService.fastingIdBase + 10000 + (fastingId % 1000) * 5 + index;

  static int _endId(int fastingId) =>
      NotificationService.fastingIdBase + 50000 + (fastingId % 10000);

  static int _dailyId(int fastingId, int dayIndex) =>
      NotificationService.fastingIdBase + 60000 + (fastingId % 200) * 100 + dayIndex;

  static int _urgentId(int fastingId) =>
      NotificationService.fastingIdBase + 90000 + (fastingId % 10000);

  /// Record an ID so it can be cancelled later.
  void _trackId(int fastingId, int notifId) {
    _scheduledIds.putIfAbsent(fastingId, () => <int>{});
    _scheduledIds[fastingId]!.add(notifId);
  }

  /// Show immediate fasting reminder
  Future<void> showFastingReminder({
    required int fastingId,
    required String title,
    required String message,
    required String surgeryType,
  }) async {
    final notificationService = NotificationService();
    final id = _startId(fastingId);

    await notificationService.showNotification(
      id: id,
      title: '🍽️ $title',
      body: message,
      summary: 'Type d\'intervention : $surgeryType',
      channelId: NotificationService.fastingChannelId,
      payload: 'fasting_${fastingId}_reminder',
    );

    _trackId(fastingId, id);
    debugPrint('✅ Fasting reminder shown: $title (notifId=$id)');
  }

  /// Schedule fasting start reminder
  /// Returns true if notification was scheduled successfully.
  Future<bool> scheduleFastingStartReminder({
    required int fastingId,
    required DateTime surgeryDateTime,
    required String surgeryType,
    required Duration fastingDuration,
  }) async {
    final notificationService = NotificationService();
    final id = _startId(fastingId);

    // Calculate when fasting should start
    final fastingStartTime = surgeryDateTime.subtract(fastingDuration);

    debugPrint('🔔 [FastNotif] Scheduling fasting start: notifId=$id, startTime=$fastingStartTime');

    // Only schedule if it's in the future
    if (fastingStartTime.isBefore(DateTime.now())) {
      debugPrint(
          '⚠️ Fasting start time is in the past. Showing immediate reminder instead.');
      await showFastingReminder(
        fastingId: fastingId,
        title: 'Début de la période de jeûne',
        message: 'Votre période de jeûne aurait dû commencer.',
        surgeryType: surgeryType,
      );
      return true;
    }

    final result = await notificationService.scheduleNotification(
      id: id,
      title: '🍽️ Votre période de jeûne commence',
      body: 'Ne mangez et ne buvez plus rien à partir de maintenant.',
      scheduledDate: fastingStartTime,
      channelId: NotificationService.fastingChannelId,
      payload: 'fasting_${fastingId}_start',
    );

    _trackId(fastingId, id);
    debugPrint(
        '${result ? '✅' : '❌'} Fasting start reminder ${result ? 'scheduled' : 'FAILED'} for: $fastingStartTime (notifId=$id)');
    return result;
  }

  /// Schedule pre-surgery preparation reminders
  /// Sends multiple reminders: 24h before, 12h before, 6h before, 3h before, 1h before
  Future<void> schedulePreSurgeryReminders({
    required int fastingId,
    required DateTime surgeryDateTime,
    required String surgeryType,
  }) async {
    final notificationService = NotificationService();
    final now = DateTime.now();

    // Array of hours before surgery to send reminders
    final remindersBeforeSurgery = [24, 12, 6, 3, 1];

    for (int i = 0; i < remindersBeforeSurgery.length; i++) {
      final hoursBeforeId = remindersBeforeSurgery[i];
      final scheduledTime =
          surgeryDateTime.subtract(Duration(hours: hoursBeforeId));

      // Skip if time is in the past
      if (scheduledTime.isBefore(now)) continue;

      final id = _preSurgeryId(fastingId, i);

      await notificationService.scheduleNotification(
        id: id,
        title: '⏰ Rappel d\'intervention - $hoursBeforeId heures',
        body: 'N\'oubliez pas de suivre les consignes préopératoires.',
        scheduledDate: scheduledTime,
        channelId: NotificationService.fastingChannelId,
        payload: 'fasting_${fastingId}_pre_${hoursBeforeId}h',
      );

      _trackId(fastingId, id);
      debugPrint(
          '✅ Pre-surgery reminder scheduled: ${hoursBeforeId}h before (notifId=$id)');
    }
  }

  /// Schedule fasting completion reminder (post-surgery)
  /// Returns true if notification was scheduled successfully.
  Future<bool> scheduleFastingEndReminder({
    required int fastingId,
    required DateTime surgeryDateTime,
    required String surgeryType,
    required Duration recoveryDuration,
  }) async {
    final notificationService = NotificationService();

    // Fasting ends after surgery + recovery time
    final fastingEndTime = surgeryDateTime.add(recoveryDuration);
    final id = _endId(fastingId);

    debugPrint('🔔 [FastNotif] Scheduling fasting end: notifId=$id, endTime=$fastingEndTime');

    final result = await notificationService.scheduleNotification(
      id: id,
      title: '✅ Vous pouvez maintenant manger',
      body: 'Votre période de jeûne est terminée. Vous pouvez commencer à manger léger.',
      scheduledDate: fastingEndTime,
      channelId: NotificationService.fastingChannelId,
      payload: 'fasting_${fastingId}_end',
    );

    _trackId(fastingId, id);
    debugPrint(
        '${result ? '✅' : '❌'} Fasting end reminder ${result ? 'scheduled' : 'FAILED'} for: $fastingEndTime (notifId=$id)');

    // Dump all pending for diagnostics
    await notificationService.debugDumpPendingNotifications();

    return result;
  }

  /// Schedule daily fasting instructions reminder
  Future<void> scheduleDailyFastingInstructions({
    required int fastingId,
    required String instruction,
    required TimeOfDay reminderTime,
    required int daysBeforeSurgery,
  }) async {
    final notificationService = NotificationService();

    final now = DateTime.now();
    var scheduledTime =
        DateTime(now.year, now.month, now.day, reminderTime.hour, reminderTime.minute);

    // If time has passed today, start from tomorrow
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    // Schedule for each day before surgery
    for (int i = 0; i < daysBeforeSurgery; i++) {
      final notificationTime = scheduledTime.add(Duration(days: i));
      final id = _dailyId(fastingId, i);

      await notificationService.scheduleNotification(
        id: id,
        title: '📋 Consigne préopératoire',
        body: instruction,
        scheduledDate: notificationTime,
        channelId: NotificationService.fastingChannelId,
        payload: 'fasting_${fastingId}_day_$i',
      );

      _trackId(fastingId, id);
      debugPrint('✅ Daily instruction scheduled for day $i (notifId=$id)');
    }
  }

  /// Cancel all fasting-related reminders for a given fastingId.
  /// Uses the tracked ID set instead of brute-force iteration.
  Future<void> cancelAllFastingReminders(int fastingId) async {
    final notificationService = NotificationService();

    final ids = _scheduledIds[fastingId];
    if (ids != null && ids.isNotEmpty) {
      for (final id in ids) {
        await notificationService.cancelNotification(id);
      }
      debugPrint('✅ Cancelled ${ids.length} fasting reminders for fastingId=$fastingId');
      _scheduledIds.remove(fastingId);
    } else {
      // Fallback: cancel the well-known IDs for this fastingId
      debugPrint('⚠️ No tracked IDs for fastingId=$fastingId — cancelling known IDs');
      await notificationService.cancelNotification(_startId(fastingId));
      await notificationService.cancelNotification(_endId(fastingId));
      await notificationService.cancelNotification(_urgentId(fastingId));
      for (int i = 0; i < 5; i++) {
        await notificationService.cancelNotification(_preSurgeryId(fastingId, i));
      }
      for (int i = 0; i < 100; i++) {
        await notificationService.cancelNotification(_dailyId(fastingId, i));
      }
    }
  }

  /// Show urgent alert (e.g., emergency instruction)
  Future<void> showUrgentAlert({
    required int fastingId,
    required String title,
    required String message,
  }) async {
    final notificationService = NotificationService();
    final id = _urgentId(fastingId);

    await notificationService.showNotification(
      id: id,
      title: '🚨 $title',
      body: message,
      channelId: NotificationService.urgentChannelId,
      payload: 'fasting_${fastingId}_urgent',
    );

    _trackId(fastingId, id);
    debugPrint('✅ Urgent fasting alert shown (notifId=$id)');
  }

  /// Get all pending fasting reminders
  Future<int> getActiveFastingReminders() async {
    final notificationService = NotificationService();
    try {
      final notifications = await notificationService.getPendingNotifications();
      // Filter to only fasting IDs (300,000–399,999)
      final fastingNotifs = notifications.where((n) =>
          n.id >= NotificationService.fastingIdBase &&
          n.id < NotificationService.fastingIdBase + 100000);
      debugPrint('📋 Pending fasting reminders: ${fastingNotifs.length}');
      return fastingNotifs.length;
    } catch (e) {
      debugPrint('Error fetching active fasting reminders: $e');
      return 0;
    }
  }

  /// Called when user confirms they started fasting
  Future<void> confirmFastingStarted(int fastingId) async {
    debugPrint('✅ User confirmed fasting started - ID: $fastingId');
  }
}
