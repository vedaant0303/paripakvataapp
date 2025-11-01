class KickCount {
  final String id;
  final String pregnancyId;
  final String userId;
  final DateTime date;
  final int kickCount;
  final int? timeToTenKicksMinutes;
  final String? notes;
  final DateTime createdAt;

  KickCount({
    required this.id,
    required this.pregnancyId,
    required this.userId,
    required this.date,
    required this.kickCount,
    this.timeToTenKicksMinutes,
    this.notes,
    required this.createdAt,
  });

  // Check if 10-kick test is complete
  bool get tenKickTestComplete => kickCount >= 10;

  // Get status message
  String get statusMessage {
    if (kickCount >= 10) {
      if (timeToTenKicksMinutes != null) {
        if (timeToTenKicksMinutes! <= 120) {
          return 'Normal - 10 kicks in ${timeToTenKicksMinutes} minutes';
        } else {
          return 'Consider contacting your doctor - took longer than 2 hours';
        }
      }
      return '10 kicks reached';
    }
    return '$kickCount kicks counted';
  }

  factory KickCount.fromJson(Map<String, dynamic> json) {
    return KickCount(
      id: json['id'] as String,
      pregnancyId: json['pregnancy_id'] as String,
      userId: json['user_id'] as String,
      date: DateTime.parse(json['date'] as String),
      kickCount: json['kick_count'] as int? ?? 0,
      timeToTenKicksMinutes: json['time_to_ten_kicks_minutes'] as int?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancy_id': pregnancyId,
      'user_id': userId,
      'date': date.toIso8601String().split('T')[0],
      'kick_count': kickCount,
      'time_to_ten_kicks_minutes': timeToTenKicksMinutes,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  KickCount copyWith({
    String? id,
    String? pregnancyId,
    String? userId,
    DateTime? date,
    int? kickCount,
    int? timeToTenKicksMinutes,
    String? notes,
    DateTime? createdAt,
  }) {
    return KickCount(
      id: id ?? this.id,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      kickCount: kickCount ?? this.kickCount,
      timeToTenKicksMinutes:
          timeToTenKicksMinutes ?? this.timeToTenKicksMinutes,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
