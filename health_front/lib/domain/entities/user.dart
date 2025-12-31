import 'patient_info.dart';
import 'doctor_info.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? profileImage;
  final PatientInfo? patientInfo;
  final DoctorInfo? doctorInfo;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImage,
    this.patientInfo,
    this.doctorInfo,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'patient',
      profileImage: json['profileImage'] as String?,
      patientInfo: json['patientInfo'] != null
          ? PatientInfo.fromJson(json['patientInfo'] as Map<String, dynamic>)
          : null,
      doctorInfo: json['doctorInfo'] != null
          ? DoctorInfo.fromJson(json['doctorInfo'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      if (profileImage != null) 'profileImage': profileImage,
      if (patientInfo != null) 'patientInfo': patientInfo!.toJson(),
      if (doctorInfo != null) 'doctorInfo': doctorInfo!.toJson(),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profileImage,
    PatientInfo? patientInfo,
    DoctorInfo? doctorInfo,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profileImage: profileImage ?? this.profileImage,
      patientInfo: patientInfo ?? this.patientInfo,
      doctorInfo: doctorInfo ?? this.doctorInfo,
    );
  }
}
