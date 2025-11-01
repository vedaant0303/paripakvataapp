class Contraction {
  final String id;
  final String pregnancyId;
  final String userId;
  final DateTime startTime;
  final DateTime? endTime;
  final int? durationSeconds;
  final String? intensity; // 'mild', 'moderate', 'strong'
  final String? notes;
  final DateTime createdAt;

  Contraction({
    required this.id,
    required this.pregnancyId,
    required this.userId,
    required this.startTime,
    this.endTime,
    this.durationSeconds,
    this.intensity,
    this.notes,
    required this.createdAt,
  });

  // Check if contraction is still ongoing
  bool get isOngoing => endTime == null;

  // Get duration in readable format
  String get durationFormatted {
    if (durationSeconds == null) return '--';
    final minutes = durationSeconds! ~/ 60;
    final seconds = durationSeconds! % 60;
    return '${minutes}m ${seconds}s';
  }

  // Calculate frequency with previous contraction (in minutes)
  static double? calculateFrequency(
      Contraction current, Contraction? previous) {
    if (previous == null) return null;
    final timeBetween = current.startTime.difference(previous.startTime);
    return timeBetween.inSeconds / 60.0;
  }

  factory Contraction.fromJson(Map<String, dynamic> json) {
    return Contraction(
      id: json['id'] as String,
      pregnancyId: json['pregnancy_id'] as String,
      userId: json['user_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
      durationSeconds: json['duration_seconds'] as int?,
      intensity: json['intensity'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancy_id': pregnancyId,
      'user_id': userId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'duration_seconds': durationSeconds,
      'intensity': intensity,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Contraction copyWith({
    String? id,
    String? pregnancyId,
    String? userId,
    DateTime? startTime,
    DateTime? endTime,
    int? durationSeconds,
    String? intensity,
    String? notes,
    DateTime? createdAt,
  }) {
    return Contraction(
      id: id ?? this.id,
      pregnancyId: pregnancyId ?? this.pregnancyId,
      userId: userId ?? this.userId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      intensity: intensity ?? this.intensity,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
