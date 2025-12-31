class PatientInfo {
  final String? dateOfBirth;
  final String? phoneNumber;
  final String? address;
  final List<String>? medicalHistory;
  final List<String>? allergies;
  final List<String>? currentMedications;
  final String? emergencyContact;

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
      dateOfBirth: json['dateOfBirth'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      address: json['address'] as String?,
      medicalHistory: json['medicalHistory'] != null
          ? List<String>.from(json['medicalHistory'] as List)
          : null,
      allergies: json['allergies'] != null
          ? List<String>.from(json['allergies'] as List)
          : null,
      currentMedications: json['currentMedications'] != null
          ? List<String>.from(json['currentMedications'] as List)
          : null,
      emergencyContact: json['emergencyContact'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (address != null) 'address': address,
      if (medicalHistory != null) 'medicalHistory': medicalHistory,
      if (allergies != null) 'allergies': allergies,
      if (currentMedications != null) 'currentMedications': currentMedications,
      if (emergencyContact != null) 'emergencyContact': emergencyContact,
    };
  }
}
