// DEPRECATED: This file is no longer used
// 
// Migration Guide:
// ================
// Previously: FirebaseNotificationService().initialize()
// Now use:    NotificationService().initialize(
//               onNotificationReceived: (notification) { },
//               onActionReceived: (action) { },
//             )
//
// Why the change?
// - Removed Firebase dependency (reduces app size)
// - Using awesome_notifications (more flexible)
// - Easier testing and offline support
// - No backend configuration needed
//
// See: lib/services/notification_service.dart for full implementation
//
// This file is kept for reference only and can be deleted.

// ============ DEPRECATED CODE BELOW - DO NOT USE ============

/*
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:SurgeryPrepa/firebase_options.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Background message handler - must be a top-level function
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint('Handling a background message: ${message.messageId}');
  debugPrint('Message data: ${message.data}');
}

class FirebaseNotificationService {
  static final FirebaseNotificationService _instance =
      FirebaseNotificationService._internal();

  factory FirebaseNotificationService() {
    return _instance;
  }

  FirebaseNotificationService._internal();

  /// Initialize() - DEPRECATED
  /// Please use NotificationService().initialize() instead
  Future<void> initialize() async {
    debugPrint('⚠️  FirebaseNotificationService is deprecated.');
    debugPrint('Use NotificationService from notification_service.dart instead.');
  }
}
*/
