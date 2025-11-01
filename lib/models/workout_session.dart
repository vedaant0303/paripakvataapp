class WorkoutSession {
  final String id;
  final String userId;
  final String workoutType;
  final int durationMinutes;
  final String intensity; // 'low', 'moderate', 'high'
  final int? caloriesBurned;
  final String? notes;
  final DateTime workoutDate;
  final String? workoutTime;
  final DateTime createdAt;

  WorkoutSession({
    required this.id,
    required this.userId,
    required this.workoutType,
    required this.durationMinutes,
    required this.intensity,
    this.caloriesBurned,
    this.notes,
    required this.workoutDate,
    this.workoutTime,
    required this.createdAt,
  });

  // Calculate calories if not provided (estimation based on intensity and duration)
  int get estimatedCalories {
    if (caloriesBurned != null) return caloriesBurned!;

    double caloriesPerMinute;
    switch (intensity.toLowerCase()) {
      case 'low':
        caloriesPerMinute = 3.0;
        break;
      case 'moderate':
        caloriesPerMinute = 5.0;
        break;
      case 'high':
        caloriesPerMinute = 7.0;
        break;
      default:
        caloriesPerMinute = 4.0;
    }

    return (durationMinutes * caloriesPerMinute).round();
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      workoutType: json['workout_type'] as String,
      durationMinutes: json['duration_minutes'] as int,
      intensity: json['intensity'] as String,
      caloriesBurned: json['calories_burned'] as int?,
      notes: json['notes'] as String?,
      workoutDate: DateTime.parse(json['workout_date'] as String),
      workoutTime: json['workout_time'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'workout_type': workoutType,
      'duration_minutes': durationMinutes,
      'intensity': intensity,
      'calories_burned': caloriesBurned,
      'notes': notes,
      'workout_date': workoutDate.toIso8601String().split('T')[0],
      'workout_time': workoutTime,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
