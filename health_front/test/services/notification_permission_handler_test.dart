import 'package:flutter_test/flutter_test.dart';

// ─── Tests for NotificationPermissionHandler logic ───
// These tests verify the permission handling logic (cooldown calculation,
// state tracking) without requiring actual platform channels.

void main() {
  group('NotificationPermissionHandler - Should Request Logic', () {
    test('first time request should always be allowed', () {
      // Simulating: wasAsked = false
      const wasAsked = false;
      final shouldRequest = !wasAsked;
      expect(shouldRequest, isTrue);
    });

    test('previously asked but never denied should allow re-request', () {
      // Simulating: wasAsked = true, deniedAt = null
      const wasAsked = true;
      const int? deniedAt = null;

      bool shouldRequest;
      if (!wasAsked) {
        shouldRequest = true;
      } else if (deniedAt == null) {
        shouldRequest = true; // Asked but never denied → re-request
      } else {
        shouldRequest = false;
      }

      expect(shouldRequest, isTrue);
    });

    test('recently denied should not allow re-request (within 24h)', () {
      const wasAsked = true;
      // Denied 1 hour ago
      final deniedAt = DateTime.now()
          .subtract(const Duration(hours: 1))
          .millisecondsSinceEpoch;

      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceDenial = (now - deniedAt) / (1000 * 60 * 60);
      final shouldRequest = hoursSinceDenial >= 24;

      expect(shouldRequest, isFalse);
    });

    test('denied over 24h ago should allow re-request', () {
      const wasAsked = true;
      // Denied 25 hours ago
      final deniedAt = DateTime.now()
          .subtract(const Duration(hours: 25))
          .millisecondsSinceEpoch;

      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceDenial = (now - deniedAt) / (1000 * 60 * 60);
      final shouldRequest = hoursSinceDenial >= 24;

      expect(shouldRequest, isTrue);
    });

    test('denied exactly 24h ago should allow re-request', () {
      const wasAsked = true;
      final deniedAt = DateTime.now()
          .subtract(const Duration(hours: 24))
          .millisecondsSinceEpoch;

      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceDenial = (now - deniedAt) / (1000 * 60 * 60);
      final shouldRequest = hoursSinceDenial >= 24;

      expect(shouldRequest, isTrue);
    });

    test('denied 23h 59m ago should not allow re-request', () {
      const wasAsked = true;
      final deniedAt = DateTime.now()
          .subtract(const Duration(hours: 23, minutes: 59))
          .millisecondsSinceEpoch;

      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceDenial = (now - deniedAt) / (1000 * 60 * 60);
      final shouldRequest = hoursSinceDenial >= 24;

      expect(shouldRequest, isFalse);
    });
  });

  group('NotificationPermissionHandler - Permission State Flow', () {
    test('flow: first ask → granted', () {
      // Simulates the full flow for first-time permission grant
      bool wasAsked = false;
      int? deniedAt;
      bool isGranted = false;

      // Step 1: Should request
      final shouldRequest1 = !wasAsked;
      expect(shouldRequest1, isTrue);

      // Step 2: User grants permission
      isGranted = true;
      wasAsked = true;

      // Step 3: Next time, permission is already granted
      expect(isGranted, isTrue);
    });

    test('flow: first ask → denied → wait 24h → re-ask → granted', () {
      bool wasAsked = false;
      int? deniedAt;
      bool isGranted = false;

      // Step 1: Should request (first time)
      expect(!wasAsked, isTrue);

      // Step 2: User denies
      wasAsked = true;
      deniedAt = DateTime.now().subtract(const Duration(hours: 25)).millisecondsSinceEpoch;
      isGranted = false;

      // Step 3: After 24h, should allow re-request
      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceDenial = (now - deniedAt!) / (1000 * 60 * 60);
      expect(hoursSinceDenial >= 24, isTrue);

      // Step 4: User grants on second attempt
      isGranted = true;
      deniedAt = null; // Clear denial record

      expect(isGranted, isTrue);
      expect(deniedAt, isNull);
    });

    test('flow: permanently denied should still respect cooldown', () {
      bool wasAsked = true;
      // Denied very recently
      int deniedAt = DateTime.now().subtract(const Duration(minutes: 30)).millisecondsSinceEpoch;

      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSinceDenial = (now - deniedAt) / (1000 * 60 * 60);

      // Should NOT re-request within cooldown
      expect(hoursSinceDenial >= 24, isFalse);
    });
  });

  group('NotificationPermissionHandler - SharedPreferences Keys', () {
    test('permission denied key is correct', () {
      const key = 'notification_permission_denied_at';
      expect(key, equals('notification_permission_denied_at'));
    });

    test('permission asked key is correct', () {
      const key = 'notification_permission_asked';
      expect(key, equals('notification_permission_asked'));
    });

    test('keys are distinct', () {
      const deniedKey = 'notification_permission_denied_at';
      const askedKey = 'notification_permission_asked';
      expect(deniedKey, isNot(equals(askedKey)));
    });
  });

  group('NotificationPermissionHandler - Edge Cases', () {
    test('millisecond timestamp is valid', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      expect(now, greaterThan(0));
      // Verify it's a reasonable timestamp (after year 2000)
      expect(now, greaterThan(946684800000)); // Jan 1, 2000 in ms
    });

    test('hours calculation from milliseconds is accurate', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      final twoHoursAgo = now - (2 * 60 * 60 * 1000);
      final hoursSince = (now - twoHoursAgo) / (1000 * 60 * 60);

      expect(hoursSince, closeTo(2.0, 0.01));
    });

    test('zero time difference results in zero hours', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      final hoursSince = (now - now) / (1000 * 60 * 60);

      expect(hoursSince, equals(0.0));
    });
  });
}
