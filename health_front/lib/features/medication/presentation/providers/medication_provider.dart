
import 'package:SurgeryPrepa/features/medication/data/medication_repository.dart';
import 'package:SurgeryPrepa/features/medication/models/medication_model.dart';
import 'package:flutter/foundation.dart';


class MedicationProvider extends ChangeNotifier {
  final MedicationRepository _repo;

  bool _loading = false;
  String? _error;
  dynamic _lastResponse;
  List<MedicationModel> _medications = [];

  List<MedicationModel> get medications => _medications;

  MedicationProvider([MedicationRepository? repo]) : _repo = repo ?? MedicationRepository();

  bool get loading => _loading;
  String? get error => _error;
  dynamic get lastResponse => _lastResponse;

  Future<void> addMedication(MedicationModel med) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final payload = med.toJson();
      debugPrint('[MedicationProvider] addMedication payload: $payload');
      final resp = await _repo.addMedication(payload);
      _lastResponse = resp;
      debugPrint('[MedicationProvider] addMedication response: $resp');
      // Try to extract the created medication from the response and append it
      try {
        MedicationModel? created;
        if (resp is Map) {
          final data = resp['data'];
          if (data is Map<String, dynamic>) {
            created = MedicationModel.fromJson(data);
          } else if (data != null) {
            // sometimes data may be returned as dynamic map
            final map = Map<String, dynamic>.from(data as Map);
            created = MedicationModel.fromJson(map);
          } else {
            // fallback: maybe the response itself is the created object
            try {
              final map = Map<String, dynamic>.from(resp as Map);
              created = MedicationModel.fromJson(map);
            } catch (_) {}
          }
        }

        if (created != null) {
          _medications.insert(0, created);
          debugPrint('[MedicationProvider] appended created medication to local list');
          debugPrint('[MedicationProvider] medications length: ${_medications.length}');
        } else {
          // If we couldn't parse a created object, refresh the list from server
          await fetchMedications();
        }
      } catch (e) {
        debugPrint('[MedicationProvider] post-add parse/refresh error: $e');
        await fetchMedications();
      }
    } catch (e, st) {
      _error = e.toString();
      debugPrint('[MedicationProvider] addMedication error: $_error');
      debugPrint('$st');
      rethrow;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMedications({bool? active}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final resp = await _repo.getMedications(active: active);
      debugPrint('[MedicationProvider] fetchMedications response: $resp');

      List<dynamic> listData = [];
      if (resp is Map) {
        final data = resp['data'];
        if (data is List) {
          listData = data;
        } else if (data != null) {
          // single object returned under data
          listData = [data];
        } else {
          // fallback: maybe the response itself is the object
          listData = [resp];
        }
      } else if (resp is List) {
        listData = resp;
      }

      _medications = listData.map((e) {
        final map = e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map);
        return MedicationModel.fromJson(map);
      }).toList();
    } catch (e, st) {
      _error = e.toString();
      debugPrint('[MedicationProvider] fetchMedications error: $_error');
      debugPrint('$st');
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
