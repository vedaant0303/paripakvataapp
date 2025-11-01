class DoctorReview {
  final String id;
  final String doctorId;
  final String patientId;
  final String? consultationId;
  final int rating;
  final String? comment;
  final int helpfulCount;
  final bool isVerified;
  final DateTime createdAt;

  DoctorReview({
    required this.id,
    required this.doctorId,
    required this.patientId,
    this.consultationId,
    required this.rating,
    this.comment,
    this.helpfulCount = 0,
    this.isVerified = false,
    required this.createdAt,
  });

  factory DoctorReview.fromJson(Map<String, dynamic> json) {
    return DoctorReview(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String,
      patientId: json['patient_id'] as String,
      consultationId: json['consultation_id'] as String?,
      rating: json['rating'] as int,
      comment: json['comment'] as String?,
      helpfulCount: json['helpful_count'] as int? ?? 0,
      isVerified: json['is_verified'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor_id': doctorId,
      'patient_id': patientId,
      'consultation_id': consultationId,
      'rating': rating,
      'comment': comment,
      'helpful_count': helpfulCount,
      'is_verified': isVerified,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
