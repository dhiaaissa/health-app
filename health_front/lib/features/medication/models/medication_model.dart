class MedicationModel {
  String name;
  String type;
  String? dosage;
  String frequency;
  List<String> times;
  String? instructions;
  String? startDate;
  String? endDate;
  bool reminders;
  String? notes;

  MedicationModel({
    required this.name,
    required this.type,
    this.dosage,
    required this.frequency,
    required this.times,
    this.instructions,
    this.startDate,
    this.endDate,
    this.reminders = true,
    this.notes,
  });

  factory MedicationModel.fromJson(Map<String, dynamic> json) {
    return MedicationModel(
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      dosage: json['dosage']?.toString(),
      frequency: json['frequency']?.toString() ?? '',
      times: (json['times'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      instructions: json['instructions']?.toString(),
      startDate: json['startDate']?.toString(),
      endDate: json['endDate']?.toString(),
      reminders: json['reminders'] == null ? true : (json['reminders'] as bool),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      if (dosage != null) 'dosage': dosage,
      'frequency': frequency,
      'times': times,
      if (instructions != null) 'instructions': instructions,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      'reminders': reminders,
      if (notes != null) 'notes': notes,
    };
  }
}
