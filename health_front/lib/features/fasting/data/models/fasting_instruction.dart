class FastingInstruction {
  final String id;
  final String patientId;
  final String doctorId;
  final DateTime operationDate;
  final String? operationType;
  final List<String> extraFastingRules;
  final List<String> hygieneInstructions;
  final List<String> administrativeInstructions;
  final List<String> medicalExceptions;
  final List<String> personalNotes;
  final bool isActive;
  final String? doctorNotes;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Populated fields
  final PatientInfo? patient;
  final DoctorInfo? doctor;

  FastingInstruction({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.operationDate,
    this.operationType,
    required this.extraFastingRules,
    required this.hygieneInstructions,
    required this.administrativeInstructions,
    required this.medicalExceptions,
    required this.personalNotes,
    required this.isActive,
    this.doctorNotes,
    required this.createdAt,
    required this.updatedAt,
    this.patient,
    this.doctor,
  });

  // Factory constructor to create from JSON
  factory FastingInstruction.fromJson(Map<String, dynamic> json) {
    return FastingInstruction(
      id: json['_id'] ?? '',
      patientId: json['patient'] is String 
          ? json['patient'] 
          : json['patient']?['_id'] ?? '',
      doctorId: json['doctor'] is String 
          ? json['doctor'] 
          : json['doctor']?['_id'] ?? '',
      operationDate: DateTime.parse(json['operationDate']),
      operationType: json['operationType'],
      extraFastingRules: List<String>.from(json['extraFastingRules'] ?? []),
      hygieneInstructions: List<String>.from(json['hygieneInstructions'] ?? []),
      administrativeInstructions: List<String>.from(json['administrativeInstructions'] ?? []),
      medicalExceptions: List<String>.from(json['medicalExceptions'] ?? []),
      personalNotes: List<String>.from(json['personalNotes'] ?? []),
      isActive: json['isActive'] ?? true,
      doctorNotes: json['doctorNotes'],
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : DateTime.now(),
      patient: json['patient'] is Map 
          ? PatientInfo.fromJson(json['patient']) 
          : null,
      doctor: json['doctor'] is Map 
          ? DoctorInfo.fromJson(json['doctor']) 
          : null,
    );
  }

  // Convert to JSON for POST/PUT requests
  Map<String, dynamic> toJson() {
    return {
      'patient': patientId,
      'operationDate': operationDate.toIso8601String(),
      'operationType': operationType,
      'extraFastingRules': extraFastingRules,
      'hygieneInstructions': hygieneInstructions,
      'administrativeInstructions': administrativeInstructions,
      'medicalExceptions': medicalExceptions,
      'personalNotes': personalNotes,
      'doctorNotes': doctorNotes,
      'isActive': isActive,
    };
  }

  // Helper methods
  bool get isUpcoming => operationDate.isAfter(DateTime.now());
  
  bool get isToday {
    final now = DateTime.now();
    return operationDate.year == now.year &&
           operationDate.month == now.month &&
           operationDate.day == now.day;
  }
  
  int get daysUntilOperation {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final opDay = DateTime(operationDate.year, operationDate.month, operationDate.day);
    return opDay.difference(today).inDays;
  }

  int get daysUntil => daysUntilOperation;

  FastingInstruction copyWith({
    String? id,
    String? patientId,
    String? doctorId,
    DateTime? operationDate,
    String? operationType,
    List<String>? extraFastingRules,
    List<String>? hygieneInstructions,
    List<String>? administrativeInstructions,
    List<String>? medicalExceptions,
    List<String>? personalNotes,
    bool? isActive,
    String? doctorNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
    PatientInfo? patient,
    DoctorInfo? doctor,
  }) {
    return FastingInstruction(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      operationDate: operationDate ?? this.operationDate,
      operationType: operationType ?? this.operationType,
      extraFastingRules: extraFastingRules ?? this.extraFastingRules,
      hygieneInstructions: hygieneInstructions ?? this.hygieneInstructions,
      administrativeInstructions: administrativeInstructions ?? this.administrativeInstructions,
      medicalExceptions: medicalExceptions ?? this.medicalExceptions,
      personalNotes: personalNotes ?? this.personalNotes,
      isActive: isActive ?? this.isActive,
      doctorNotes: doctorNotes ?? this.doctorNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      patient: patient ?? this.patient,
      doctor: doctor ?? this.doctor,
    );
  }
}

// Helper classes for populated fields
class PatientInfo {
  final String id;
  final String name;
  final String email;
  final String? phoneNumber;

  PatientInfo({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
  });

  factory PatientInfo.fromJson(Map<String, dynamic> json) {
    return PatientInfo(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['patientInfo']?['phoneNumber'],
    );
  }
}

class DoctorInfo {
  final String id;
  final String name;
  final String email;
  final String? specialization;

  DoctorInfo({
    required this.id,
    required this.name,
    required this.email,
    this.specialization,
  });

  factory DoctorInfo.fromJson(Map<String, dynamic> json) {
    return DoctorInfo(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      specialization: json['doctorInfo']?['specialization'],
    );
  }
}
