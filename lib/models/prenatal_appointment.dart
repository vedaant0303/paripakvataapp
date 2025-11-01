class PrenatalAppointment {
  final String id;
  final String pregnancyId;
  final String userId;
  final String appointmentType;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String? doctorName;
  final String? location;
  final int? weekNumber;
  final List<String>? testsPlanned;
  final String? notes;
  final bool completed;
  final bool reminderEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;

  PrenatalAppointment({
    required this.id,
    required this.pregnancyId,
    required this.userId,
    required this.appointmentType,
    required this.appointmentDate,
    required this.appointmentTime,
    this.doctorName,
    this.location,
    this.weekNumber,
    this.testsPlanned,
    this.notes,
    this.completed = false,
    this.reminderEnabled = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // Get full appointment datetime
  DateTime get appointmentDateTime {
    final timeParts = appointmentTime.split(':');
    return DateTime(
      appointmentDate.year,
      appointmentDate.month,
      appointmentDate.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );
  }

  // Check if appointment is upcoming
  bool get isUpcoming {
    return !completed && appointmentDateTime.isAfter(DateTime.now());
  }

  // Check if appointment is past
  bool get isPast {
    return appointmentDateTime.isBefore(DateTime.now()) && !completed;
  }

  factory PrenatalAppointment.fromJson(Map<String, dynamic> json) {
    return PrenatalAppointment(
      id: json['id'] as String,
      pregnancyId: json['pregnancy_id'] as String,
      userId: json['user_id'] as String,
      appointmentType: json['appointment_type'] as String,
      appointmentDate: DateTime.parse(json['appointment_date'] as String),
      appointmentTime: json['appointment_time'] as String,
      doctorName: json['doctor_name'] as String?,
      location: json['location'] as String?,
      weekNumber: json['week_number'] as int?,
      testsPlanned: json['tests_planned'] != null
          ? List<String>.from(json['tests_planned'] as List)
          : null,
      notes: json['notes'] as String?,
      completed: json['completed'] as bool? ?? false,
      reminderEnabled: json['reminder_enabled'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancy_id': pregnancyId,
      'user_id': userId,
      'appointment_type': appointmentType,
      'appointment_date': appointmentDate.toIso8601String().split('T')[0],
      'appointment_time': appointmentTime,
      'doctor_name': doctorName,
      'location': location,
      'week_number': weekNumber,
      'tests_planned': testsPlanned,
      'notes': notes,
      'completed': completed,
      'reminder_enabled': reminderEnabled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  PrenatalAppointment copyWith({
    String? id,
    String? pregnancyId,
    String? userId,
    String? appointmentType,
    DateTime? appointmentDate,
    String? appointmentTime,
    String? doctorName,
    String? location,
    int? weekNumber,
    List<String>? testsPlanned,
    String? notes,
    bool? completed,
    bool? reminderEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PrenatalAppointment(
      id: id ?? this.id,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      userId: userId ?? this.userId,
      appointmentType: appointmentType ?? this.appointmentType,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      doctorName: doctorName ?? this.doctorName,
      location: location ?? this.location,
      weekNumber: weekNumber ?? this.weekNumber,
      testsPlanned: testsPlanned ?? this.testsPlanned,
      notes: notes ?? this.notes,
      completed: completed ?? this.completed,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
