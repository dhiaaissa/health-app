import 'package:flutter/foundation.dart';
import 'package:SurgeryPrepa/domain/entities/user.dart';
import 'package:SurgeryPrepa/data/remote/auth_service.dart';

class ProfileViewModel with ChangeNotifier {
  final AuthService _authService = AuthService();

  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _token;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setUser(User user) {
    _user = user;
    _error = null;
    notifyListeners();
  }

  void setToken(String token) {
    _token = token;
  }

  Future<bool> fetchProfile() async {
    if (_token == null) {
      _error = 'No token available';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.getProfile(_token!);
      if (user != null) {
        _user = user;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = 'Failed to fetch profile';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updateData) async {
    if (_token == null) {
      _error = 'No token available';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedUser =
          await _authService.updateProfile(_token!, updateData);
      if (updatedUser != null) {
        _user = updatedUser;
        _isLoading = false;
        notifyListeners();
        return true;
      }
      _error = 'Failed to update profile';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
