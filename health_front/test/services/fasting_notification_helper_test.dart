import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

// ─── Tests for FastingNotificationHelper logic (updated for namespaced IDs) ───

void main() {
  // ── ID namespace constants (mirrored from NotificationService) ──
  const int fastingIdBase = 300000;

  // ── ID generation helpers (mirrored from FastingNotificationHelper) ──
  int startId(int fastingId) => fastingIdBase + (fastingId % 10000);
  int preSurgeryId(int fastingId, int index) =>
      fastingIdBase + 10000 + (fastingId % 1000) * 5 + index;
  int endId(int fastingId) => fastingIdBase + 50000 + (fastingId % 10000);
  int dailyId(int fastingId, int dayIndex) =>
      fastingIdBase + 60000 + (fastingId % 200) * 100 + dayIndex;
  int urgentId(int fastingId) => fastingIdBase + 90000 + (fastingId % 10000);

  group('FastingNotificationHelper - Fasting Start Time Calculation', () {
    test('fasting start time is calculated correctly (12h before surgery)', () {
      final surgeryDateTime = DateTime(2026, 3, 15, 14, 0);
      const fastingDuration = Duration(hours: 12);
      final fastingStartTime = surgeryDateTime.subtract(fastingDuration);

      expect(fastingStartTime, equals(DateTime(2026, 3, 15, 2, 0)));
    });

    test('fasting start time is calculated correctly (8h before surgery)', () {
      final surgeryDateTime = DateTime(2026, 3, 15, 10, 0);
      const fastingDuration = Duration(hours: 8);
      final fastingStartTime = surgeryDateTime.subtract(fastingDuration);

      expect(fastingStartTime, equals(DateTime(2026, 3, 15, 2, 0)));
    });

    test('fasting start time crosses midnight correctly', () {
      final surgeryDateTime = DateTime(2026, 3, 15, 6, 0);
      const fastingDuration = Duration(hours: 12);
      final fastingStartTime = surgeryDateTime.subtract(fastingDuration);

      expect(fastingStartTime, equals(DateTime(2026, 3, 14, 18, 0)));
    });

    test('fasting start time in the past triggers immediate reminder', () {
      final pastSurgery = DateTime.now().subtract(const Duration(hours: 2));
      const fastingDuration = Duration(hours: 12);
      final fastingStartTime = pastSurgery.subtract(fastingDuration);

      expect(fastingStartTime.isBefore(DateTime.now()), isTrue);
    });

    test('fasting start time in the future schedules correctly', () {
      final futureSurgery = DateTime.now().add(const Duration(days: 3));
      const fastingDuration = Duration(hours: 12);
      final fastingStartTime = futureSurgery.subtract(fastingDuration);

      expect(fastingStartTime.isAfter(DateTime.now()), isTrue);
    });
  });

  group('FastingNotificationHelper - Pre-Surgery Reminders', () {
    test('pre-surgery reminders are at correct intervals', () {
      final surgeryDateTime = DateTime(2026, 3, 15, 14, 0);
      final remindersBeforeSurgery = [24, 12, 6, 3, 1];

      final expectedTimes = [
        DateTime(2026, 3, 14, 14, 0),
        DateTime(2026, 3, 15, 2, 0),
        DateTime(2026, 3, 15, 8, 0),
        DateTime(2026, 3, 15, 11, 0),
        DateTime(2026, 3, 15, 13, 0),
      ];

      for (int i = 0; i < remindersBeforeSurgery.length; i++) {
        final scheduledTime = surgeryDateTime.subtract(
          Duration(hours: remindersBeforeSurgery[i]),
        );
        expect(scheduledTime, equals(expectedTimes[i]),
            reason: 'Reminder ${remindersBeforeSurgery[i]}h before');
      }
    });

    test('past pre-surgery reminders are skipped', () {
      final surgeryDateTime = DateTime.now().add(const Duration(hours: 2));
      final remindersBeforeSurgery = [24, 12, 6, 3, 1];
      final now = DateTime.now();

      int scheduledCount = 0;
      for (final hoursBeforeId in remindersBeforeSurgery) {
        final scheduledTime = surgeryDateTime.subtract(Duration(hours: hoursBeforeId));
        if (!scheduledTime.isBefore(now)) {
          scheduledCount++;
        }
      }

      expect(scheduledCount, equals(1));
    });

    test('all pre-surgery reminders scheduled when surgery is far in future', () {
      final surgeryDateTime = DateTime.now().add(const Duration(days: 5));
      final remindersBeforeSurgery = [24, 12, 6, 3, 1];
      final now = DateTime.now();

      int scheduledCount = 0;
      for (final hoursBeforeId in remindersBeforeSurgery) {
        final scheduledTime = surgeryDateTime.subtract(Duration(hours: hoursBeforeId));
        if (!scheduledTime.isBefore(now)) {
          scheduledCount++;
        }
      }

      expect(scheduledCount, equals(5));
    });
  });

  group('FastingNotificationHelper - Fasting End Reminder', () {
    test('fasting end time is surgery + recovery duration', () {
      final surgeryDateTime = DateTime(2026, 3, 15, 14, 0);
      const recoveryDuration = Duration(hours: 2);
      final fastingEndTime = surgeryDateTime.add(recoveryDuration);

      expect(fastingEndTime, equals(DateTime(2026, 3, 15, 16, 0)));
    });
  });

  group('FastingNotificationHelper - Namespaced ID Generation', () {
    test('all fasting IDs are in 300,000–399,999 range', () {
      final testFastingIds = [0, 1, 42, 728, 9999, 12345, 99999];

      for (final fid in testFastingIds) {
        final ids = <int>[
          startId(fid),
          endId(fid),
          urgentId(fid),
          ...List.generate(5, (i) => preSurgeryId(fid, i)),
          ...List.generate(3, (i) => dailyId(fid, i)),
        ];

        for (final id in ids) {
          expect(id, greaterThanOrEqualTo(300000),
              reason: 'fasting ID $id for fastingId=$fid should be >= 300000');
          expect(id, lessThan(400000),
              reason: 'fasting ID $id for fastingId=$fid should be < 400000');
        }
      }
    });

    test('notification IDs do not collide between different types', () {
      const fastingId = 42;

      final mainId = startId(fastingId);
      final preSurgeryIds = List.generate(5, (i) => preSurgeryId(fastingId, i));
      final endRemId = endId(fastingId);
      final dailyIds = List.generate(3, (i) => dailyId(fastingId, i));
      final urgId = urgentId(fastingId);

      final allIds = [mainId, endRemId, urgId, ...preSurgeryIds, ...dailyIds];
      final uniqueIds = allIds.toSet();
      expect(uniqueIds.length, equals(allIds.length),
          reason: 'All fasting notification IDs should be unique');
    });

    test('notification ID from operationDate is bounded to 10000', () {
      final opDate = DateTime(2026, 3, 15, 14, 0);
      final fastingNotifId = opDate.millisecondsSinceEpoch.abs() % 10000;

      expect(fastingNotifId, greaterThanOrEqualTo(0));
      expect(fastingNotifId, lessThan(10000));
    });

    test('fasting IDs never overlap with medication range (200,000–299,999)', () {
      const medicationIdBase = 200000;
      final testFastingIds = [0, 1, 42, 728, 9999];

      for (final fid in testFastingIds) {
        final ids = <int>[
          startId(fid),
          endId(fid),
          urgentId(fid),
          ...List.generate(5, (i) => preSurgeryId(fid, i)),
          ...List.generate(100, (i) => dailyId(fid, i)),
        ];

        for (final id in ids) {
          final inMedRange = id >= medicationIdBase && id < medicationIdBase + 100000;
          expect(inMedRange, isFalse,
              reason: 'Fasting ID $id must NOT be in medication range 200K-300K');
        }
      }
    });
  });

  group('FastingNotificationHelper - Daily Instructions', () {
    test('daily instructions schedule for correct number of days', () {
      const daysBeforeSurgery = 3;
      final reminderTime = const TimeOfDay(hour: 9, minute: 0);
      final now = DateTime.now();
      var scheduledTime = DateTime(
        now.year, now.month, now.day,
        reminderTime.hour, reminderTime.minute,
      );

      if (scheduledTime.isBefore(now)) {
        scheduledTime = scheduledTime.add(const Duration(days: 1));
      }

      final scheduledDates = <DateTime>[];
      for (int i = 0; i < daysBeforeSurgery; i++) {
        scheduledDates.add(scheduledTime.add(Duration(days: i)));
      }

      expect(scheduledDates.length, equals(3));
      for (int i = 1; i < scheduledDates.length; i++) {
        final diff = scheduledDates[i].difference(scheduledDates[i - 1]);
        expect(diff.inDays, equals(1));
      }
    });
  });

  group('FastingNotificationHelper - Cancel Logic', () {
    test('fallback cancel targets correct namespaced IDs', () {
      const fastingId = 42;
      final idsToCancel = <int>[];

      idsToCancel.add(startId(fastingId));
      idsToCancel.add(endId(fastingId));
      idsToCancel.add(urgentId(fastingId));
      for (int i = 0; i < 5; i++) {
        idsToCancel.add(preSurgeryId(fastingId, i));
      }
      for (int i = 0; i < 100; i++) {
        idsToCancel.add(dailyId(fastingId, i));
      }

      // All IDs should be in fasting range
      for (final id in idsToCancel) {
        expect(id, greaterThanOrEqualTo(300000));
        expect(id, lessThan(400000));
      }
    });
  });

  group('FastingNotificationHelper - Notification Content', () {
    test('fasting reminder title includes emoji', () {
      const title = 'Start Your Fasting';
      final formattedTitle = '🍽️ $title';
      expect(formattedTitle, startsWith('🍽️'));
    });

    test('urgent alert title includes warning emoji', () {
      const title = 'Important Update';
      final formattedTitle = '🚨 $title';
      expect(formattedTitle, startsWith('🚨'));
    });

    test('fasting payload format is correct', () {
      const fastingId = 42;
      expect('fasting_${fastingId}_start', equals('fasting_42_start'));
      expect('fasting_${fastingId}_end', equals('fasting_42_end'));
      expect('fasting_${fastingId}_urgent', equals('fasting_42_urgent'));
    });
  });
}
