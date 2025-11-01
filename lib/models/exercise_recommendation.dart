class ExerciseRecommendation {
  final String id;
  final String workoutType;
  final String category;
  final String description;
  final int? durationMinutes;
  final double? caloriesPerMinute;
  final bool suitableForPregnancy;
  final bool suitableDuringPeriod;
  final String? intensity;
  final List<String>? benefits;
  final List<String>? precautions;

  ExerciseRecommendation({
    required this.id,
    required this.workoutType,
    required this.category,
    required this.description,
    this.durationMinutes,
    this.caloriesPerMinute,
    this.suitableForPregnancy = false,
    this.suitableDuringPeriod = true,
    this.intensity,
    this.benefits,
    this.precautions,
  });

  factory ExerciseRecommendation.fromJson(Map<String, dynamic> json) {
    return ExerciseRecommendation(
      id: json['id'] as String,
      workoutType: json['workout_type'] as String,
      category: json['category'] as String,
      description: json['description'] as String,
      durationMinutes: json['duration_minutes'] as int?,
      caloriesPerMinute: json['calories_per_minute'] != null
          ? (json['calories_per_minute'] as num).toDouble()
          : null,
      suitableForPregnancy: json['suitable_for_pregnancy'] as bool? ?? false,
      suitableDuringPeriod: json['suitable_during_period'] as bool? ?? true,
      intensity: json['intensity'] as String?,
      benefits: json['benefits'] != null
          ? List<String>.from(json['benefits'] as List)
          : null,
      precautions: json['precautions'] != null
          ? List<String>.from(json['precautions'] as List)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workout_type': workoutType,
      'category': category,
      'description': description,
      'duration_minutes': durationMinutes,
      'calories_per_minute': caloriesPerMinute,
      'suitable_for_pregnancy': suitableForPregnancy,
      'suitable_during_period': suitableDuringPeriod,
      'intensity': intensity,
      'benefits': benefits,
      'precautions': precautions,
    };
  }
}
