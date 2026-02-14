import 'package:flutter/material.dart';
import 'package:SurgeryPrepa/services/notification_service.dart';

/// Medication Notification Helper
/// Schedules and manages all medication-related notifications.
///
/// All notification IDs are namespaced under [NotificationService.medicationIdBase]
/// (200,000–299,999) to prevent collisions with fasting or other notifications.

class MedicationNotificationHelper {
  static final MedicationNotificationHelper _instance =
      MedicationNotificationHelper._internal();

  MedicationNotificationHelper._internal();

  factory MedicationNotificationHelper() {
    return _instance;
  }

  /// Tracks all scheduled notification IDs for targeted cancellation.
  /// Map key = original medicationId, value = set of scheduled notification IDs.
  final Map<int, Set<int>> _scheduledIds = {};

  // ── ID generation helpers (all within 200,000–299,999) ──
  static int _earlyId(int medicationId) =>
      NotificationService.medicationIdBase + (medicationId % 50000);

  static int _exactId(int medicationId) =>
      NotificationService.medicationIdBase + 50000 + (medicationId % 50000);

  /// Record an ID so it can be cancelled later.
  void _trackId(int medicationId, int notifId) {
    _scheduledIds.putIfAbsent(medicationId, () => <int>{});
    _scheduledIds[medicationId]!.add(notifId);
  }

  /// Show immediate medication reminder
  Future<void> showMedicationReminder({
    required int medicationId,
    required String medicationName,
    required String dosage,
    required String instructions,
  }) async {
    final notificationService = NotificationService();
    final id = _earlyId(medicationId);

    await notificationService.showNotification(
      id: id,
      title: '💊 Rappel de médicament',
      body: '$medicationName - $dosage',
      summary: instructions,
      channelId: NotificationService.medicationChannelId,
      payload: 'medication_${medicationId}_taken',
    );

    _trackId(medicationId, id);
    debugPrint('✅ Medication reminder shown for: $medicationName (notifId=$id)');
  }

  /// Schedule medication reminder at specific time
  /// Sends TWO notifications: 5 minutes before + at the exact time
  /// Returns true if BOTH notifications were scheduled successfully.
  Future<bool> scheduleMedicationReminder({
    required int medicationId,
    required String medicationName,
    required String dosage,
    required TimeOfDay time,
  }) async {
    final notificationService = NotificationService();

    // Calculate 5-minute early reminder time
    final earlyMinutes = time.minute - 5;
    final earlyTime = TimeOfDay(
      hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
      minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
    );

    final earlyId = _earlyId(medicationId);
    final exactId = _exactId(medicationId);

    debugPrint('🔔 [MedNotif] Scheduling for "$medicationName": earlyId=$earlyId exactId=$exactId');
    debugPrint('🔔 [MedNotif] Early time: ${earlyTime.hour}:${earlyTime.minute}, Exact time: ${time.hour}:${time.minute}');

    // 1) 5-minute advance reminder
    final earlyResult = await notificationService.scheduleDailyNotification(
      id: earlyId,
      title: '⏰ Rappel dans 5 minutes',
      body: 'Préparez-vous à prendre $medicationName - $dosage',
      time: earlyTime,
      channelId: NotificationService.medicationChannelId,
      payload: 'medication_${medicationId}_early',
    );

    // 2) Exact time reminder
    final exactResult = await notificationService.scheduleDailyNotification(
      id: exactId,
      title: '💊 C\'est l\'heure de prendre votre médicament',
      body: '$medicationName - $dosage',
      time: time,
      channelId: NotificationService.medicationChannelId,
      payload: 'medication_${medicationId}_daily',
    );

    _trackId(medicationId, earlyId);
    _trackId(medicationId, exactId);

    final success = earlyResult && exactResult;
    if (success) {
      debugPrint(
          '✅ [MedNotif] Daily reminders scheduled for $medicationName at ${earlyTime.hour}:${earlyTime.minute} and ${time.hour}:${time.minute}');
    } else {
      debugPrint(
          '❌ [MedNotif] FAILED to schedule for $medicationName — early=$earlyResult exact=$exactResult');
    }

    // Verify the notifications are actually pending
    await notificationService.debugDumpPendingNotifications();

    return success;
  }

  /// Schedule medication for specific days (e.g., every weekday)
  /// daysOfWeek: [1,2,3,4,5] = Monday to Friday
  /// Returns true if all notifications were scheduled successfully.
  Future<bool> scheduleWeeklyMedicationReminder({
    required int medicationId,
    required String medicationName,
    required String dosage,
    required TimeOfDay time,
    required List<int> daysOfWeek,
  }) async {
    final notificationService = NotificationService();

    // Calculate 5-minute early reminder time
    final earlyMinutes = time.minute - 5;
    final earlyTime = TimeOfDay(
      hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
      minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
    );

    final earlyId = _earlyId(medicationId);
    final exactId = _exactId(medicationId);

    debugPrint('🔔 [MedNotif] Scheduling weekly for "$medicationName": earlyId=$earlyId exactId=$exactId days=$daysOfWeek');

    // 1) 5-minute advance reminder
    final earlyResult = await notificationService.scheduleWeeklyNotification(
      id: earlyId,
      title: '⏰ Rappel dans 5 minutes',
      body: 'Préparez-vous à prendre $medicationName - $dosage',
      time: earlyTime,
      daysOfWeek: daysOfWeek,
      channelId: NotificationService.medicationChannelId,
      payload: 'medication_${medicationId}_early_weekly',
    );

    // 2) Exact time reminder
    final exactResult = await notificationService.scheduleWeeklyNotification(
      id: exactId,
      title: '💊 C\'est l\'heure de prendre votre médicament',
      body: '$medicationName - $dosage',
      time: time,
      daysOfWeek: daysOfWeek,
      channelId: NotificationService.medicationChannelId,
      payload: 'medication_${medicationId}_weekly',
    );

    _trackId(medicationId, earlyId);
    _trackId(medicationId, exactId);

    final success = earlyResult && exactResult;
    if (success) {
      debugPrint(
          '✅ [MedNotif] Weekly reminders scheduled for $medicationName on days: $daysOfWeek');
    } else {
      debugPrint(
          '❌ [MedNotif] FAILED weekly schedule for $medicationName — early=$earlyResult exact=$exactResult');
    }

    // Verify the notifications are actually pending
    await notificationService.debugDumpPendingNotifications();

    return success;
  }

  /// Cancel medication reminder (both early and exact-time notifications)
  Future<void> cancelMedicationReminder(int medicationId) async {
    final notificationService = NotificationService();

    final ids = _scheduledIds[medicationId];
    if (ids != null && ids.isNotEmpty) {
      for (final id in ids) {
        await notificationService.cancelNotification(id);
      }
      debugPrint('✅ Cancelled ${ids.length} medication reminders for medicationId=$medicationId');
      _scheduledIds.remove(medicationId);
    } else {
      // Fallback: cancel the two well-known IDs
      final earlyId = _earlyId(medicationId);
      final exactId = _exactId(medicationId);
      await notificationService.cancelNotification(earlyId);
      await notificationService.cancelNotification(exactId);
      debugPrint('✅ Cancelled medication reminders (fallback): earlyId=$earlyId, exactId=$exactId');
    }
  }

  /// Get all pending medication reminders
  Future<int> getActiveMedicationReminders() async {
    final notificationService = NotificationService();
    try {
      final notifications = await notificationService.getPendingNotifications();
      // Filter to only medication IDs (200,000–299,999)
      final medNotifs = notifications.where((n) =>
          n.id >= NotificationService.medicationIdBase &&
          n.id < NotificationService.medicationIdBase + 100000);
      debugPrint('📋 Pending medication reminders: ${medNotifs.length}');
      return medNotifs.length;
    } catch (e) {
      debugPrint('Error fetching active reminders: $e');
      return 0;
    }
  }

  /// Called when user taps "Medication Taken" button
  Future<void> markMedicationAsTaken(int medicationId) async {
    debugPrint('✅ Marked medication ID $medicationId as taken');
  }

  /// Snooze medication reminder by N minutes
  Future<void> snoozeMedicationReminder({
    required int medicationId,
    required String medicationName,
    required String dosage,
    required int minutesToSnooze,
  }) async {
    final notificationService = NotificationService();
    final id = _earlyId(medicationId);
    final snoozeTime = DateTime.now().add(Duration(minutes: minutesToSnooze));

    await notificationService.scheduleNotification(
      id: id,
      title: '💊 Reporté : $medicationName',
      body: '$medicationName - $dosage',
      scheduledDate: snoozeTime,
      channelId: NotificationService.medicationChannelId,
      payload: 'medication_${medicationId}_snooze',
    );

    _trackId(medicationId, id);
    debugPrint(
        '⏰ Snoozed medication reminder for $minutesToSnooze minutes (notifId=$id)');
  }
}
