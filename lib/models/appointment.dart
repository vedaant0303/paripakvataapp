class Appointment {
  final int? id;
  final String userId;
  final String title;
  final String doctorName;
  final String? location;
  final DateTime appointmentDate;
  final String appointmentTime;
  final String? notes;
  final bool reminderEnabled;
  final bool? emailReminderSent;
  final bool? emailArrivalSent;
  final DateTime? lastNotificationSent;
  final DateTime? createdAt;

  Appointment({
    this.id,
    required this.userId,
    required this.title,
    required this.doctorName,
    this.location,
    required this.appointmentDate,
    required this.appointmentTime,
    this.notes,
    this.reminderEnabled = true,
    this.emailReminderSent = false,
    this.emailArrivalSent = false,
    this.lastNotificationSent,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'title': title,
      'doctor_name': doctorName,
      'location': location,
      'appointment_date': appointmentDate.toIso8601String(),
      'appointment_time': appointmentTime,
      'notes': notes,
      'reminder_enabled': reminderEnabled,
      'email_reminder_sent': emailReminderSent,
      'email_arrival_sent': emailArrivalSent,
      'last_notification_sent': lastNotificationSent?.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      doctorName: json['doctor_name'],
      location: json['location'],
      appointmentDate: DateTime.parse(json['appointment_date']),
      appointmentTime: json['appointment_time'],
      notes: json['notes'],
      reminderEnabled: json['reminder_enabled'] ?? true,
      emailReminderSent: json['email_reminder_sent'] ?? false,
      emailArrivalSent: json['email_arrival_sent'] ?? false,
      lastNotificationSent: json['last_notification_sent'] != null
          ? DateTime.parse(json['last_notification_sent'])
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Appointment copyWith({
    int? id,
    String? userId,
    String? title,
    String? doctorName,
    String? location,
    DateTime? appointmentDate,
    String? appointmentTime,
    String? notes,
    bool? reminderEnabled,
    bool? emailReminderSent,
    bool? emailArrivalSent,
    DateTime? lastNotificationSent,
    DateTime? createdAt,
  }) {
    return Appointment(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      doctorName: doctorName ?? this.doctorName,
      location: location ?? this.location,
      appointmentDate: appointmentDate ?? this.appointmentDate,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      notes: notes ?? this.notes,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      emailReminderSent: emailReminderSent ?? this.emailReminderSent,
      emailArrivalSent: emailArrivalSent ?? this.emailArrivalSent,
      lastNotificationSent: lastNotificationSent ?? this.lastNotificationSent,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
