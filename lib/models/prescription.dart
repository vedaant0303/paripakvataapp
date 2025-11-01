class Prescription {
  final String id;
  final String consultationId;
  final String doctorId;
  final String patientId;
  final List<Medication>? medications;
  final String? diagnosis;
  final String? additionalNotes;
  final DateTime? followUpDate;
  final String? fileUrl;
  final DateTime createdAt;

  Prescription({
    required this.id,
    required this.consultationId,
    required this.doctorId,
    required this.patientId,
    this.medications,
    this.diagnosis,
    this.additionalNotes,
    this.followUpDate,
    this.fileUrl,
    required this.createdAt,
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    List<Medication>? meds;
    if (json['medications'] != null) {
      final medsList = json['medications'] as List;
      meds = medsList.map((m) => Medication.fromJson(m)).toList();
    }

    return Prescription(
      id: json['id'] as String,
      consultationId: json['consultation_id'] as String,
      doctorId: json['doctor_id'] as String,
      patientId: json['patient_id'] as String,
      medications: meds,
      diagnosis: json['diagnosis'] as String?,
      additionalNotes: json['additional_notes'] as String?,
      followUpDate: json['follow_up_date'] != null
          ? DateTime.parse(json['follow_up_date'] as String)
          : null,
      fileUrl: json['file_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'consultation_id': consultationId,
      'doctor_id': doctorId,
      'patient_id': patientId,
      'medications': medications?.map((m) => m.toJson()).toList(),
      'diagnosis': diagnosis,
      'additional_notes': additionalNotes,
      'follow_up_date': followUpDate?.toIso8601String().split('T')[0],
      'file_url': fileUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class Medication {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String? instructions;

  Medication({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    this.instructions,
  });

  factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      name: json['name'] as String,
      dosage: json['dosage'] as String,
      frequency: json['frequency'] as String,
      duration: json['duration'] as String,
      instructions: json['instructions'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'dosage': dosage,
      'frequency': frequency,
      'duration': duration,
      'instructions': instructions,
    };
  }
}
