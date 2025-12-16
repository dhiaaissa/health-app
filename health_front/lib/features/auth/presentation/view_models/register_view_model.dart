import 'package:SurgeryPrepa/features/auth/data/auth_repository.dart';
import 'package:flutter/foundation.dart';

class RegisterViewModel extends ChangeNotifier {
  final AuthRepository _repo;

  bool _loading = false;
  String? _error;
  dynamic _lastResponse;

  RegisterViewModel([AuthRepository? repo]) : _repo = repo ?? AuthRepository();

  bool get loading => _loading;
  String? get error => _error;
  dynamic get lastResponse => _lastResponse;

  Future<bool> register(Map<String, dynamic> payload) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final resp = await _repo.register(payload);
      _lastResponse = resp;

      // If we got here without an exception treat as success.
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
