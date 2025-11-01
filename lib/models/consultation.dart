class Consultation {
  final String id;
  final String doctorId;
  final String patientId;
  final DateTime appointmentDate;
  final String timeSlot;
  final String status; // scheduled, completed, cancelled, no_show, in_progress
  final String consultationType; // video, audio, chat
  final double consultationFee;
  final String paymentStatus; // pending, paid, refunded, failed
  final String? paymentId;
  final String? meetingLink;
  final int durationMinutes;
  final String? patientNotes;
  final String? doctorNotes;
  final String? symptoms;
  final String? diagnosis;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Consultation({
    required this.id,
    required this.doctorId,
    required this.patientId,
    required this.appointmentDate,
    required this.timeSlot,
    this.status = 'scheduled',
    this.consultationType = 'video',
    required this.consultationFee,
    this.paymentStatus = 'pending',
    this.paymentId,
    this.meetingLink,
    this.durationMinutes = 30,
    this.patientNotes,
    this.doctorNotes,
    this.symptoms,
    this.diagnosis,
    this.startedAt,
    this.endedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Consultation.fromJson(Map<String, dynamic> json) {
    return Consultation(
      id: json['id'] as String,
      doctorId: json['doctor_id'] as String,
      patientId: json['patient_id'] as String,
      appointmentDate: DateTime.parse(json['appointment_date'] as String),
      timeSlot: json['time_slot'] as String,
      status: json['status'] as String? ?? 'scheduled',
      consultationType: json['consultation_type'] as String? ?? 'video',
      consultationFee: (json['consultation_fee'] as num).toDouble(),
      paymentStatus: json['payment_status'] as String? ?? 'pending',
      paymentId: json['payment_id'] as String?,
      meetingLink: json['meeting_link'] as String?,
      durationMinutes: json['duration_minutes'] as int? ?? 30,
      patientNotes: json['patient_notes'] as String?,
      doctorNotes: json['doctor_notes'] as String?,
      symptoms: json['symptoms'] as String?,
      diagnosis: json['diagnosis'] as String?,
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctor_id': doctorId,
      'patient_id': patientId,
      'appointment_date': appointmentDate.toIso8601String().split('T')[0],
      'time_slot': timeSlot,
      'status': status,
      'consultation_type': consultationType,
      'consultation_fee': consultationFee,
      'payment_status': paymentStatus,
      'payment_id': paymentId,
      'meeting_link': meetingLink,
      'duration_minutes': durationMinutes,
      'patient_notes': patientNotes,
      'doctor_notes': doctorNotes,
      'symptoms': symptoms,
      'diagnosis': diagnosis,
      'started_at': startedAt?.toIso8601String(),
      'ended_at': endedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  bool get isUpcoming =>
      appointmentDate.isAfter(DateTime.now()) && status == 'scheduled';
  bool get isPast => appointmentDate.isBefore(DateTime.now());
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';
  bool get canJoin => status == 'scheduled' || status == 'in_progress';
  bool get isPaid => paymentStatus == 'paid';

  String get statusDisplay {
    switch (status) {
      case 'scheduled':
        return 'Scheduled';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      case 'no_show':
        return 'No Show';
      case 'in_progress':
        return 'In Progress';
      default:
        return status;
    }
  }

  String get typeDisplay {
    switch (consultationType) {
      case 'video':
        return 'Video Call';
      case 'audio':
        return 'Audio Call';
      case 'chat':
        return 'Chat';
      default:
        return consultationType;
    }
  }
}
