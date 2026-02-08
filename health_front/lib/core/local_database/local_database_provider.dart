import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'hive_service.dart';

/// Medication cache model (JSON compatible)
class MedicationCacheModel {
  final String id;
  final String name;
  final String type;
  final String? dosage;
  final String frequency;
  final List<String> times;
  final String? instructions;
  final String? startDate;
  final String? endDate;
  final bool reminders;
  final String? notes;
  final DateTime cachedAt;
  final bool isSynced;

  MedicationCacheModel({
    required this.id,
    required this.name,
    required this.type,
    this.dosage,
    required this.frequency,
    required this.times,
    this.instructions,
    this.startDate,
    this.endDate,
    required this.reminders,
    this.notes,
    required this.cachedAt,
    this.isSynced = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'dosage': dosage,
    'frequency': frequency,
    'times': times,
    'instructions': instructions,
    'startDate': startDate,
    'endDate': endDate,
    'reminders': reminders,
    'notes': notes,
    'cachedAt': cachedAt.toIso8601String(),
    'isSynced': isSynced,
  };

  static MedicationCacheModel fromJson(Map<String, dynamic> json) =>
      MedicationCacheModel(
        id: json['id'] ?? 'local_${DateTime.now().millisecondsSinceEpoch}',
        name: json['name'] ?? '',
        type: json['type'] ?? 'pill',
        dosage: json['dosage'],
        frequency: json['frequency'] ?? 'once',
        times: List<String>.from(json['times'] ?? []),
        instructions: json['instructions'],
        startDate: json['startDate'],
        endDate: json['endDate'],
        reminders: json['reminders'] ?? true,
        notes: json['notes'],
        cachedAt: DateTime.tryParse(json['cachedAt'] ?? '') ?? DateTime.now(),
        isSynced: json['isSynced'] ?? true,
      );

  MedicationCacheModel copyWith({
    String? id,
    String? name,
    String? type,
    String? dosage,
    String? frequency,
    List<String>? times,
    String? instructions,
    String? startDate,
    String? endDate,
    bool? reminders,
    String? notes,
    DateTime? cachedAt,
    bool? isSynced,
  }) =>
      MedicationCacheModel(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        dosage: dosage ?? this.dosage,
        frequency: frequency ?? this.frequency,
        times: times ?? this.times,
        instructions: instructions ?? this.instructions,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        reminders: reminders ?? this.reminders,
        notes: notes ?? this.notes,
        cachedAt: cachedAt ?? this.cachedAt,
        isSynced: isSynced ?? this.isSynced,
      );
}

/// Provider for local database operations using Hive
/// Handles caching of medications and offline support
class LocalDatabaseProvider extends ChangeNotifier {
  final HiveService _hiveService;
  late Box<dynamic> _medicationBox;

  LocalDatabaseProvider([HiveService? hiveService])
      : _hiveService = hiveService ?? HiveService();

  /// Initialize local database
  Future<void> initialize() async {
    try {
      await _hiveService.initialize();
      _medicationBox = _hiveService.getMedicationBox();
      debugPrint('✅ LocalDatabaseProvider initialized');
    } catch (e) {
      debugPrint('❌ Error initializing LocalDatabaseProvider: $e');
      rethrow;
    }
  }

  /// Cache a single medication
  Future<void> cacheMedication(MedicationCacheModel medication) async {
    try {
      await _medicationBox.put(medication.id, medication.toJson());
      debugPrint('✅ Cached medication: ${medication.name}');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error caching medication: $e');
      rethrow;
    }
  }

  /// Cache multiple medications
  Future<void> cacheMedications(List<MedicationCacheModel> medications) async {
    try {
      final Map<String, dynamic> medicationMap = {};
      for (var med in medications) {
        medicationMap[med.id] = med.toJson();
      }
      await _medicationBox.putAll(medicationMap);
      debugPrint('✅ Cached ${medications.length} medications');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error caching medications: $e');
      rethrow;
    }
  }

  /// Get all cached medications
  List<MedicationCacheModel> getAllCachedMedications() {
    try {
      return _medicationBox.values
          .map((json) => MedicationCacheModel.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    } catch (e) {
      debugPrint('❌ Error retrieving cached medications: $e');
      return [];
    }
  }

  /// Get medication by ID
  MedicationCacheModel? getMedicationById(String id) {
    try {
      final json = _medicationBox.get(id);
      if (json != null) {
        return MedicationCacheModel.fromJson(Map<String, dynamic>.from(json));
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error retrieving medication by ID: $e');
      return null;
    }
  }

  /// Get unsynced medications (local additions)
  List<MedicationCacheModel> getUnsyncedMedications() {
    try {
      return _medicationBox.values
          .map((json) => MedicationCacheModel.fromJson(Map<String, dynamic>.from(json)))
          .where((med) => !med.isSynced)
          .toList();
    } catch (e) {
      debugPrint('❌ Error retrieving unsynced medications: $e');
      return [];
    }
  }

  /// Update medication sync status
  Future<void> markMedicationAsSynced(String id) async {
    try {
      final json = _medicationBox.get(id);
      if (json != null) {
        final medication = MedicationCacheModel.fromJson(Map<String, dynamic>.from(json));
        final updated = medication.copyWith(isSynced: true);
        await _medicationBox.put(id, updated.toJson());
        debugPrint('✅ Marked medication $id as synced');
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ Error marking medication as synced: $e');
      rethrow;
    }
  }

  /// Delete medication from cache
  Future<void> deleteMedication(String id) async {
    try {
      await _medicationBox.delete(id);
      debugPrint('✅ Deleted medication from cache: $id');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error deleting medication: $e');
      rethrow;
    }
  }

  /// Clear all cached medications
  Future<void> clearAllMedications() async {
    try {
      await _hiveService.clearBox(HiveService.medicationBoxName);
      debugPrint('✅ Cleared all cached medications');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error clearing medications: $e');
      rethrow;
    }
  }

  /// Get cache statistics
  Map<String, dynamic> getCacheStats() {
    try {
      final allMeds = getAllCachedMedications();
      final unsyncedMeds = allMeds.where((m) => !m.isSynced).toList();
      final oldestCache = allMeds.isNotEmpty
          ? allMeds.map((m) => m.cachedAt).reduce((a, b) => a.isBefore(b) ? a : b)
          : null;
      final newestCache = allMeds.isNotEmpty
          ? allMeds.map((m) => m.cachedAt).reduce((a, b) => a.isAfter(b) ? a : b)
          : null;

      return {
        'totalMedications': allMeds.length,
        'unsyncedMedications': unsyncedMeds.length,
        'oldestCacheTimestamp': oldestCache?.toIso8601String(),
        'newestCacheTimestamp': newestCache?.toIso8601String(),
      };
    } catch (e) {
      debugPrint('❌ Error getting cache stats: $e');
      return {};
    }
  }
}
