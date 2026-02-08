import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Hive database service for local caching
class HiveService {
  static final HiveService _instance = HiveService._internal();
  static const String medicationBoxName = 'medications';

  HiveService._internal();

  factory HiveService() {
    return _instance;
  }

  /// Initialize Hive database
  Future<void> initialize() async {
    try {
      // Initialize Hive
      await Hive.initFlutter();

      // Note: Hive adapters are generated automatically by build_runner
      // In production, run: flutter pub run build_runner build

      // Open boxes
      await Hive.openBox<Map>(medicationBoxName);

      debugPrint('✅ Hive database initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing Hive: $e');
      rethrow;
    }
  }

  /// Get medications box
  Box<Map> getMedicationBox() {
    return Hive.box<Map>(medicationBoxName);
  }

  /// Close all boxes
  Future<void> closeBoxes() async {
    try {
      await Hive.close();
      debugPrint('✅ All Hive boxes closed');
    } catch (e) {
      debugPrint('❌ Error closing Hive boxes: $e');
    }
  }

  /// Clear all data from specific box
  Future<void> clearBox(String boxName) async {
    try {
      final box = Hive.box(boxName);
      await box.clear();
      debugPrint('✅ Cleared box: $boxName');
    } catch (e) {
      debugPrint('❌ Error clearing box $boxName: $e');
    }
  }

  /// Clear all data from all boxes
  Future<void> clearAllBoxes() async {
    try {
      await Hive.deleteBoxFromDisk(medicationBoxName);
      debugPrint('✅ All Hive boxes cleared');
    } catch (e) {
      debugPrint('❌ Error clearing all boxes: $e');
    }
  }
}
