import 'package:SurgeryPrepa/features/auth/data/auth_repository.dart';
import 'package:flutter/foundation.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _repo;

  bool _loading = false;
  String? _error;
  dynamic _lastResponse;
  dynamic _user;

  LoginViewModel([AuthRepository? repo]) : _repo = repo ?? AuthRepository();

  bool get loading => _loading;
  String? get error => _error;
  dynamic get lastResponse => _lastResponse;
  dynamic get user => _user;

  Future<bool> login(Map<String, dynamic> payload) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final resp = await _repo.login(payload);
      _lastResponse = resp;

      // fetch session
      try {
        final me = await _repo.getMe();
        _user = me is Map && me['data'] != null ? me['data'] : me;
      } catch (_) {
        // ignore me fetch errors here; user may still be logged in
      }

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
