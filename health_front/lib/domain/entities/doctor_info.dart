class DoctorInfo {
  final String? specialization;
  final String? licenseNumber;
  final String? phoneNumber;
  final String? bio;
  final double? rating;
  final List<String>? qualifications;

  DoctorInfo({
    this.specialization,
    this.licenseNumber,
    this.phoneNumber,
    this.bio,
    this.rating,
    this.qualifications,
  });

  factory DoctorInfo.fromJson(Map<String, dynamic> json) {
    return DoctorInfo(
      specialization: json['specialization'] as String?,
      licenseNumber: json['licenseNumber'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      bio: json['bio'] as String?,
      rating: json['rating'] as double?,
      qualifications: json['qualifications'] != null
          ? List<String>.from(json['qualifications'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (specialization != null) 'specialization': specialization,
      if (licenseNumber != null) 'licenseNumber': licenseNumber,
      if (phoneNumber != null) 'phoneNumber': phoneNumber,
      if (bio != null) 'bio': bio,
      if (rating != null) 'rating': rating,
      if (qualifications != null) 'qualifications': qualifications,
    };
  }
}
