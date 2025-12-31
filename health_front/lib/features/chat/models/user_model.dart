class ChatUser {
  final String id;
  final String name;
  final String email;
  final String role; // 'patient', 'doctor', 'admin'
  final String? profileImage;
  final PatientInfo? patientInfo;
  final DoctorInfo? doctorInfo;
  final bool isActive;
  final bool isVerified;
  final DateTime? lastLogin;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImage,
    this.patientInfo,
    this.doctorInfo,
    this.isActive = true,
    this.isVerified = false,
    this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatUser.fromJson(Map<String, dynamic> json) {
    return ChatUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'patient',
      profileImage: json['profileImage']?.toString(),
      patientInfo: json['patientInfo'] != null
          ? PatientInfo.fromJson(json['patientInfo'] as Map<String, dynamic>)
          : null,
      doctorInfo: json['doctorInfo'] != null
          ? DoctorInfo.fromJson(json['doctorInfo'] as Map<String, dynamic>)
          : null,
      isActive: json['isActive'] ?? true,
      isVerified: json['isVerified'] ?? false,
      lastLogin: json['lastLogin'] != null
          ? DateTime.parse(json['lastLogin'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'].toString())
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'role': role,
      if (profileImage != null) 'profileImage': profileImage,
      if (patientInfo != null) 'patientInfo': patientInfo!.toJson(),
      if (doctorInfo != null) 'doctorInfo': doctorInfo!.toJson(),
      'isActive': isActive,
      'isVerified': isVerified,
      if (lastLogin != null) 'lastLogin': lastLogin!.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isDoctor => role == 'doctor';
  bool get isPatient => role == 'patient';
  bool get isAdmin => role == 'admin';
}

class PatientInfo {
  final DateTime? dateOfBirth;
  final String? phoneNumber;
  final String? address;
  final List<String>? medicalHistory;
  final List<String>? allergies;
  final List<String>? currentMedications;
  final EmergencyContact? emergencyContact;

  PatientInfo({
    this.dateOfBirth,
    this.phoneNumber,
    this.address,
    this.medicalHistory,
    this.allergies,
    this.currentMedications,
    this.emergencyContact,
  });

  factory PatientInfo.fromJson(Map<String, dynamic> json) {
    return PatientInfo(
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'].toString())
          : null,
      phoneNumber: json['phoneNumber']?.toString(),
      address: json['address']?.toString(),
      medicalHistory: (json['medicalHistory'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      allergies:
          (json['allergies'] as List<dynamic>?)?.map((e) => e.toString()).toList(),
      currentMedications: (json['currentMedications'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      emergencyContact: json['emergencyContact'] != null
          ? EmergencyContact.fromJson(
              json['emergencyContact'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth!.toIso8601String(),
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (address != null) 'address': address,
      if (medicalHistory != null) 'medicalHistory': medicalHistory,
      if (allergies != null) 'allergies': allergies,
      if (currentMedications != null) 'currentMedications': currentMedications,
      if (emergencyContact != null) 'emergencyContact': emergencyContact!.toJson(),
    };
  }
}

class EmergencyContact {
  final String? name;
  final String? relationship;
  final String? phoneNumber;

  EmergencyContact({this.name, this.relationship, this.phoneNumber});

  factory EmergencyContact.fromJson(Map<String, dynamic> json) {
    return EmergencyContact(
      name: json['name']?.toString(),
      relationship: json['relationship']?.toString(),
      phoneNumber: json['phoneNumber']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (relationship != null) 'relationship': relationship,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
    };
  }
}

class DoctorInfo {
  final String? specialization;
  final String? licenseNumber;
  final String? department;
  final int? yearsOfExperience;
  final AvailableHours? availableHours;

  DoctorInfo({
    this.specialization,
    this.licenseNumber,
    this.department,
    this.yearsOfExperience,
    this.availableHours,
  });

  factory DoctorInfo.fromJson(Map<String, dynamic> json) {
    return DoctorInfo(
      specialization: json['specialization']?.toString(),
      licenseNumber: json['licenseNumber']?.toString(),
      department: json['department']?.toString(),
      yearsOfExperience: json['yearsOfExperience'] as int?,
      availableHours: json['availableHours'] != null
          ? AvailableHours.fromJson(
              json['availableHours'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (specialization != null) 'specialization': specialization,
      if (licenseNumber != null) 'licenseNumber': licenseNumber,
      if (department != null) 'department': department,
      if (yearsOfExperience != null) 'yearsOfExperience': yearsOfExperience,
      if (availableHours != null) 'availableHours': availableHours!.toJson(),
    };
  }
}

class AvailableHours {
  final String? start;
  final String? end;

  AvailableHours({this.start, this.end});

  factory AvailableHours.fromJson(Map<String, dynamic> json) {
    return AvailableHours(
      start: json['start']?.toString(),
      end: json['end']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (start != null) 'start': start,
      if (end != null) 'end': end,
    };
  }
}
