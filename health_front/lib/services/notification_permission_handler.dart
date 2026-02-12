import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Enhanced notification permission handler
class NotificationPermissionHandler {
  static const String _permissionDeniedKey = 'notification_permission_denied_at';
  static const String _permissionAskedKey = 'notification_permission_asked';
  
  /// Request notification permissions with user-friendly handling
  static Future<bool> requestNotificationPermission() async {
    try {
      // First, check if permission is already granted
      final currentStatus = await Permission.notification.status;
      if (currentStatus.isGranted) {
        return true;
      }

      // Check if we should request (respects 24h cooldown after denial)
      if (await _shouldRequestPermission()) {
        final status = await Permission.notification.request();
        
        // Always record that we asked
        await _recordPermissionAsked();

        if (status.isDenied) {
          await _recordPermissionDenial();
          return false;
        }
        
        if (status.isPermanentlyDenied) {
          await _recordPermissionDenial();
          return false;
        }
        
        if (status.isGranted) {
          // Clear any previous denial record since permission is now granted
          await _clearPermissionDenial();
        }

        return status.isGranted;
      }
      
      return false;
    } catch (e) {
      return false;
    }
  }
  
  /// Check if notification permission is granted
  static Future<bool> isNotificationPermissionGranted() async {
    try {
      final status = await Permission.notification.status;
      return status.isGranted;
    } catch (e) {
      return false;
    }
  }
  
  /// Determine if we should show permission request dialog.
  /// Returns true if:
  ///   - Permission has never been asked before, OR
  ///   - Permission was denied but 24 hours have passed since denial
  /// Returns false only during the 24-hour cooldown after an explicit denial.
  static Future<bool> _shouldRequestPermission() async {
    final prefs = await SharedPreferences.getInstance();
    final wasAsked = prefs.getBool(_permissionAskedKey) ?? false;
    
    // Never asked before → always request
    if (!wasAsked) {
      return true;
    }
    
    // Was asked before — check if there was a denial
    final deniedAt = prefs.getInt(_permissionDeniedKey);
    if (deniedAt == null) {
      // Was asked but never denied → permission was granted previously
      // but may have been revoked in settings. Always allow re-request.
      return true;
    }

    // Was denied — enforce 24-hour cooldown
    final now = DateTime.now().millisecondsSinceEpoch;
    final hoursSinceDenial = (now - deniedAt) / (1000 * 60 * 60);
    return hoursSinceDenial >= 24;
  }

  /// Clear denial record (called when permission is granted)
  static Future<void> _clearPermissionDenial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_permissionDeniedKey);
  }
  
  /// Record that permission was denied
  static Future<void> _recordPermissionDenial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _permissionDeniedKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }
  
  /// Record that permission was asked
  static Future<void> _recordPermissionAsked() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_permissionAskedKey, true);
  }
  
  /// Open app settings to allow manualally granting notification permission
  static Future<void> openNotificationSettings() async {
    try {
      await openAppSettings();
    } catch (e) {
      print('Error opening app settings: $e');
    }
  }
}
