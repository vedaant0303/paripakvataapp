class WellnessGoal {
  final String id;
  final String userId;
  final int dailyWaterGoalMl;
  final int weeklyWorkoutGoal;
  final List<String>? preferredWorkoutTimes;
  final String? fitnessLevel; // 'beginner', 'intermediate', 'advanced'
  final List<String>? healthConditions;
  final bool isPregnant;
  final bool isMenstruating;
  final DateTime createdAt;
  final DateTime updatedAt;

  WellnessGoal({
    required this.id,
    required this.userId,
    this.dailyWaterGoalMl = 2000,
    this.weeklyWorkoutGoal = 3,
    this.preferredWorkoutTimes,
    this.fitnessLevel,
    this.healthConditions,
    this.isPregnant = false,
    this.isMenstruating = false,
    required this.createdAt,
    required this.updatedAt,
  });

  // Get recommended water intake based on pregnancy status
  int get recommendedWaterIntake {
    if (isPregnant) return 2400; // 2.4L for pregnancy
    return dailyWaterGoalMl;
  }

  factory WellnessGoal.fromJson(Map<String, dynamic> json) {
    return WellnessGoal(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      dailyWaterGoalMl: json['daily_water_goal_ml'] as int? ?? 2000,
      weeklyWorkoutGoal: json['weekly_workout_goal'] as int? ?? 3,
      preferredWorkoutTimes: json['preferred_workout_times'] != null
          ? List<String>.from(json['preferred_workout_times'] as List)
          : null,
      fitnessLevel: json['fitness_level'] as String?,
      healthConditions: json['health_conditions'] != null
          ? List<String>.from(json['health_conditions'] as List)
          : null,
      isPregnant: json['is_pregnant'] as bool? ?? false,
      isMenstruating: json['is_menstruating'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'daily_water_goal_ml': dailyWaterGoalMl,
      'weekly_workout_goal': weeklyWorkoutGoal,
      'preferred_workout_times': preferredWorkoutTimes,
      'fitness_level': fitnessLevel,
      'health_conditions': healthConditions,
      'is_pregnant': isPregnant,
      'is_menstruating': isMenstruating,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  WellnessGoal copyWith({
    String? id,
    String? userId,
    int? dailyWaterGoalMl,
    int? weeklyWorkoutGoal,
    List<String>? preferredWorkoutTimes,
    String? fitnessLevel,
    List<String>? healthConditions,
    bool? isPregnant,
    bool? isMenstruating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WellnessGoal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dailyWaterGoalMl: dailyWaterGoalMl ?? this.dailyWaterGoalMl,
      weeklyWorkoutGoal: weeklyWorkoutGoal ?? this.weeklyWorkoutGoal,
      preferredWorkoutTimes:
          preferredWorkoutTimes ?? this.preferredWorkoutTimes,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      healthConditions: healthConditions ?? this.healthConditions,
      isPregnant: isPregnant ?? this.isPregnant,
      isMenstruating: isMenstruating ?? this.isMenstruating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
