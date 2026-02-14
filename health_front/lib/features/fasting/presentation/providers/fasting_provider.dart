import 'package:SurgeryPrepa/features/fasting/data/models/fasting_instruction.dart';
import 'package:SurgeryPrepa/features/fasting/data/services/fasting_service.dart';
import 'package:SurgeryPrepa/services/secure_token_service.dart';
import 'package:flutter/material.dart';

class FastingProvider with ChangeNotifier {
  final FastingService _fastingService = FastingService();
  final SecureTokenService _tokenService = SecureTokenService();

  List<FastingInstruction> _instructions = [];
  FastingInstruction? _currentInstruction;
  bool _isLoading = false;
  String? _error;

  // Multi-step flow state (for local surgery time calculation)
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  int _fastingHours = 8;
  String? _operationType;
  List<String> _tempPersonalNotes = [];

  // Getters
  List<FastingInstruction> get instructions => _instructions;
  FastingInstruction? get currentInstruction => _currentInstruction;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DateTime? get selectedDate => _selectedDate;
  TimeOfDay? get selectedTime => _selectedTime;
  int get fastingHours => _fastingHours;
  String? get operationType => _operationType;

  // Setters for multi-step flow
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setSelectedTime(TimeOfDay time) {
    _selectedTime = time;
    notifyListeners();
  }

  void setFastingHours(int hours) {
    _fastingHours = hours;
    notifyListeners();
  }

  void setOperationType(String type) {
    _operationType = type;
    notifyListeners();
  }

  void addTempPersonalNote(String note) {
    _tempPersonalNotes.add(note);
    notifyListeners();
  }

  void clearTempOnboardingData() {
    _selectedDate = null;
    _selectedTime = null;
    _fastingHours = 8;
    _operationType = null;
    _tempPersonalNotes = [];
    notifyListeners();
  }

  List<String> get tempPersonalNotes => _tempPersonalNotes;

  DateTime? get fastingStartDateTime {
    if (_selectedDate == null || _selectedTime == null) return null;
    final surgeryDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );
    return surgeryDateTime.subtract(Duration(hours: _fastingHours));
  }

  // Helper to get token
  Future<String?> _getToken() async {
    return _tokenService.getValidToken();
  }

  // Get upcoming instructions (including today's)
  List<FastingInstruction> get upcomingInstructions {
    final now = DateTime.now();
    final todayMidnight = DateTime(now.year, now.month, now.day);
    
    return _instructions
        .where((instruction) {
          // Include if:
          // 1. It's truly in the future
          // 2. OR it's today (regardless of exact time, so it stays on dashboard for the day)
          // 3. AND it's active
          final isToday = instruction.operationDate.year == now.year &&
                          instruction.operationDate.month == now.month &&
                          instruction.operationDate.day == now.day;
          
          return (instruction.operationDate.isAfter(now) || isToday) && instruction.isActive;
        })
        .toList()
      ..sort((a, b) => a.operationDate.compareTo(b.operationDate));
  }

  // Get today's instructions
  List<FastingInstruction> get todayInstructions {
    return _instructions
        .where((instruction) => instruction.isToday && instruction.isActive)
        .toList();
  }

  // Fetch all fasting instructions
  Future<void> fetchFastingInstructions({
    String? patientId,
    bool? active,
    bool? upcoming,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _getToken();
      _instructions = await _fastingService.getFastingInstructions(
        patientId: patientId,
        active: active,
        upcoming: upcoming,
        authToken: token,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
      _instructions = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch single fasting instruction
  Future<void> fetchFastingInstruction(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _getToken();
      _currentInstruction = await _fastingService.getFastingInstruction(id, authToken: token);
      _error = null;
    } catch (e) {
      _error = e.toString();
      _currentInstruction = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create new fasting instruction (Doctor/Admin)
  Future<bool> createFastingInstruction(FastingInstruction instruction) async {
    print('FastingProvider: Starting creation...');
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _getToken();
      print('FastingProvider: Token retrieved: ${token != null ? 'YES' : 'NO'}');
      
      final newInstruction = await _fastingService.createFastingInstruction(instruction, authToken: token);
      print('FastingProvider: Successfully created instruction with ID: ${newInstruction.id}');
      
      _instructions.insert(0, newInstruction);
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('FastingProvider: ERROR creating instruction: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update fasting instruction (Doctor/Admin)
  Future<bool> updateFastingInstruction(String id, FastingInstruction instruction) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _getToken();
      final updatedInstruction = await _fastingService.updateFastingInstruction(id, instruction, authToken: token);
      
      final index = _instructions.indexWhere((i) => i.id == id);
      if (index != -1) {
        _instructions[index] = updatedInstruction;
      }
      
      if (_currentInstruction?.id == id) {
        _currentInstruction = updatedInstruction;
      }
      
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete fasting instruction (Doctor/Admin)
  Future<bool> deleteFastingInstruction(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = await _getToken();
      await _fastingService.deleteFastingInstruction(id, authToken: token);
      _instructions.removeWhere((i) => i.id == id);
      
      if (_currentInstruction?.id == id) {
        _currentInstruction = null;
      }
      
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Toggle active status (Doctor/Admin)
  Future<bool> toggleActiveStatus(String id) async {
    try {
      final token = await _getToken();
      final updatedInstruction = await _fastingService.toggleActiveStatus(id, authToken: token);
      
      final index = _instructions.indexWhere((i) => i.id == id);
      if (index != -1) {
        _instructions[index] = updatedInstruction;
      }
      
      if (_currentInstruction?.id == id) {
        _currentInstruction = updatedInstruction;
      }
      
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Clear current instruction
  void clearCurrentInstruction() {
    _currentInstruction = null;
    notifyListeners();
  }

  FastingInstruction? get nextUpcomingInstruction {
    final upcoming = upcomingInstructions;
    if (upcoming.isEmpty) return null;
    
    // If there's one today, prioritize it even if it's technically 10 minutes ago
    // but the user just finished the flow.
    return upcoming.first;
  }
}
