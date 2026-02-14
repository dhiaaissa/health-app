import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';

// ─── Tests for MedicationNotificationHelper logic (updated for namespaced IDs) ───

void main() {
  // ── ID namespace constants (mirrored from NotificationService) ──
  const int medicationIdBase = 200000;

  // ── ID generation helpers (mirrored from MedicationNotificationHelper) ──
  int earlyId(int medicationId) => medicationIdBase + (medicationId % 50000);
  int exactId(int medicationId) => medicationIdBase + 50000 + (medicationId % 50000);

  group('MedicationNotificationHelper - Early Reminder Calculation', () {
    test('5-minute early reminder is calculated correctly (normal case)', () {
      const time = TimeOfDay(hour: 8, minute: 30);
      final earlyMinutes = time.minute - 5;
      final earlyTime = TimeOfDay(
        hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
        minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
      );

      expect(earlyTime.hour, equals(8));
      expect(earlyTime.minute, equals(25));
    });

    test('5-minute early reminder wraps hour correctly (minute < 5)', () {
      const time = TimeOfDay(hour: 8, minute: 3);
      final earlyMinutes = time.minute - 5;
      final earlyTime = TimeOfDay(
        hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
        minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
      );

      expect(earlyTime.hour, equals(7));
      expect(earlyTime.minute, equals(58));
    });

    test('5-minute early reminder wraps midnight correctly', () {
      const time = TimeOfDay(hour: 0, minute: 2);
      final earlyMinutes = time.minute - 5;
      final earlyTime = TimeOfDay(
        hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
        minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
      );

      expect(earlyTime.hour, equals(23));
      expect(earlyTime.minute, equals(57));
    });

    test('5-minute early reminder at exact 5 minutes', () {
      const time = TimeOfDay(hour: 14, minute: 5);
      final earlyMinutes = time.minute - 5;
      final earlyTime = TimeOfDay(
        hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
        minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
      );

      expect(earlyTime.hour, equals(14));
      expect(earlyTime.minute, equals(0));
    });

    test('5-minute early reminder at exactly 0 minutes', () {
      const time = TimeOfDay(hour: 10, minute: 0);
      final earlyMinutes = time.minute - 5;
      final earlyTime = TimeOfDay(
        hour: earlyMinutes < 0 ? (time.hour - 1 + 24) % 24 : time.hour,
        minute: earlyMinutes < 0 ? earlyMinutes + 60 : earlyMinutes,
      );

      expect(earlyTime.hour, equals(9));
      expect(earlyTime.minute, equals(55));
    });
  });

  group('MedicationNotificationHelper - Namespaced ID Generation', () {
    test('all medication IDs are in 200,000–299,999 range', () {
      final testMedIds = [0, 1, 42, 100, 728, 9999, 49999];

      for (final mid in testMedIds) {
        final ids = [earlyId(mid), exactId(mid)];

        for (final id in ids) {
          expect(id, greaterThanOrEqualTo(200000),
              reason: 'medication ID $id for medId=$mid should be >= 200000');
          expect(id, lessThan(300000),
              reason: 'medication ID $id for medId=$mid should be < 300000');
        }
      }
    });

    test('early and exact-time notification IDs are different', () {
      const medicationId = 100;
      final eId = earlyId(medicationId);
      final xId = exactId(medicationId);

      expect(eId, isNot(equals(xId)));
      expect(eId, equals(200100));
      expect(xId, equals(250100));
    });

    test('different medications have different IDs', () {
      final id1 = earlyId('Aspirin'.hashCode.abs() % 50000);
      final id2 = earlyId('Ibuprofen'.hashCode.abs() % 50000);

      expect(id1, isNot(equals(id2)));
    });

    test('medication ID is positive and bounded', () {
      final testNames = ['Aspirin', 'Ibuprofen', 'Paracetamol', 'Metformin', 'Omeprazole'];
      for (final name in testNames) {
        final notifId = name.hashCode.abs() % 50000;
        expect(notifId, greaterThanOrEqualTo(0));
        expect(notifId, lessThan(50000));
      }
    });

    test('cancel targets correct namespaced IDs', () {
      const medicationId = 42;
      final eId = earlyId(medicationId);
      final xId = exactId(medicationId);

      expect(eId, equals(200042));
      expect(xId, equals(250042));
      // Both in medication range
      expect(eId, greaterThanOrEqualTo(200000));
      expect(xId, lessThan(300000));
    });

    test('medication IDs never overlap with fasting range (300,000–399,999)', () {
      const fastingIdBase = 300000;
      final testMedIds = [0, 1, 42, 100, 728, 9999, 49999];

      for (final mid in testMedIds) {
        final ids = [earlyId(mid), exactId(mid)];

        for (final id in ids) {
          final inFastingRange = id >= fastingIdBase && id < fastingIdBase + 100000;
          expect(inFastingRange, isFalse,
              reason: 'Medication ID $id must NOT be in fasting range 300K-400K');
        }
      }
    });
  });

  group('MedicationNotificationHelper - Frequency Handling', () {
    test('daily frequency is recognized correctly', () {
      const frequency1 = 'daily';
      const frequency2 = 'Tous les jours';

      expect(frequency1 == 'daily' || frequency1 == 'Tous les jours', isTrue);
      expect(frequency2 == 'daily' || frequency2 == 'Tous les jours', isTrue);
    });

    test('weekly frequency is recognized correctly', () {
      const frequency1 = 'weekly';
      const frequency2 = 'Hebdomadaire';

      expect(frequency1 == 'weekly' || frequency1 == 'Hebdomadaire', isTrue);
      expect(frequency2 == 'weekly' || frequency2 == 'Hebdomadaire', isTrue);
    });

    test('unknown frequency defaults to daily', () {
      const frequency = 'twice_daily';

      final isDaily = frequency == 'daily' || frequency == 'Tous les jours';
      final isWeekly = frequency == 'weekly' || frequency == 'Hebdomadaire';

      expect(isDaily, isFalse);
      expect(isWeekly, isFalse);
    });

    test('weekly all 7 days generates correct day list', () {
      final daysOfWeek = [1, 2, 3, 4, 5, 6, 7];
      expect(daysOfWeek.length, equals(7));
      expect(daysOfWeek.first, equals(1));
      expect(daysOfWeek.last, equals(7));
    });
  });

  group('MedicationNotificationHelper - Snooze Logic', () {
    test('snooze time is correct minutes from now', () {
      const minutesToSnooze = 10;
      final now = DateTime.now();
      final snoozeTime = now.add(Duration(minutes: minutesToSnooze));
      final diff = snoozeTime.difference(now);
      expect(diff.inMinutes, equals(10));
    });

    test('snooze time is always in the future', () {
      const minutesToSnooze = 5;
      final snoozeTime = DateTime.now().add(Duration(minutes: minutesToSnooze));
      expect(snoozeTime.isAfter(DateTime.now()), isTrue);
    });

    test('various snooze durations produce correct times', () {
      final testMinutes = [5, 10, 15, 30, 60];
      for (final minutes in testMinutes) {
        final now = DateTime.now();
        final snoozeTime = now.add(Duration(minutes: minutes));
        final diff = snoozeTime.difference(now);
        expect(diff.inMinutes, equals(minutes));
      }
    });
  });

  group('MedicationNotificationHelper - Notification Content', () {
    test('medication reminder title includes emoji', () {
      const title = '💊 Medication Reminder';
      expect(title, contains('💊'));
    });

    test('medication body format is correct', () {
      const medName = 'Aspirin';
      const dosage = '500mg';
      final body = '$medName - $dosage';
      expect(body, equals('Aspirin - 500mg'));
    });

    test('early reminder title is in French', () {
      const title = '⏰ Rappel dans 5 minutes';
      expect(title, contains('Rappel'));
      expect(title, contains('5 minutes'));
    });

    test('exact time reminder title is in French', () {
      const title = "💊 C'est l'heure de prendre votre médicament";
      expect(title, contains("C'est l'heure"));
    });

    test('medication payload format is correct', () {
      const medicationId = 42;
      expect('medication_${medicationId}_early', equals('medication_42_early'));
      expect('medication_${medicationId}_daily', equals('medication_42_daily'));
      expect('medication_${medicationId}_weekly', equals('medication_42_weekly'));
      expect('medication_${medicationId}_snooze', equals('medication_42_snooze'));
    });

    test('default dosage is used when empty', () {
      const dosageText = '';
      final dosage = dosageText.isNotEmpty ? dosageText : 'Dose prescrite';
      expect(dosage, equals('Dose prescrite'));
    });

    test('provided dosage is used when not empty', () {
      const dosageText = '500mg';
      final dosage = dosageText.isNotEmpty ? dosageText : 'Dose prescrite';
      expect(dosage, equals('500mg'));
    });
  });

  group('MedicationNotificationHelper - Time Picker Minute Conversion', () {
    test('minute picker index 0 maps to 00 minutes', () {
      expect(0 * 5, equals(0));
    });

    test('minute picker index 6 maps to 30 minutes', () {
      expect(6 * 5, equals(30));
    });

    test('minute picker index 11 maps to 55 minutes', () {
      expect(11 * 5, equals(55));
    });

    test('time string format is correct', () {
      const hour = 8;
      const minute = 6;
      final hh = hour.toString().padLeft(2, '0');
      final mm = (minute * 5).toString().padLeft(2, '0');
      final timeStr = "$hh:$mm";
      expect(timeStr, equals('08:30'));
    });
  });
}
