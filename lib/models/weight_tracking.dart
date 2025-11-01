class WeightTracking {
  final String id;
  final String pregnancyId;
  final String userId;
  final int weekNumber;
  final double weight;
  final DateTime recordedAt;
  final String? notes;
  final DateTime createdAt;

  WeightTracking({
    required this.id,
    required this.pregnancyId,
    required this.userId,
    required this.weekNumber,
    required this.weight,
    required this.recordedAt,
    this.notes,
    required this.createdAt,
  });

  factory WeightTracking.fromJson(Map<String, dynamic> json) {
    return WeightTracking(
      id: json['id'] as String,
      pregnancyId: json['pregnancy_id'] as String,
      userId: json['user_id'] as String,
      weekNumber: json['week_number'] as int,
      weight: (json['weight'] as num).toDouble(),
      recordedAt: DateTime.parse(json['recorded_at'] as String),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pregnancy_id': pregnancyId,
      'user_id': userId,
      'week_number': weekNumber,
      'weight': weight,
      'recorded_at': recordedAt.toIso8601String(),
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  // Calculate weight gain from pre-pregnancy weight
  double weightGainFrom(double prePregnancyWeight) {
    return weight - prePregnancyWeight;
  }

  // Check if weight gain is within healthy range based on BMI
  String getWeightGainStatus(
      double prePregnancyBmi, double prePregnancyWeight) {
    final gain = weightGainFrom(prePregnancyWeight);

    // Healthy weight gain ranges by trimester and BMI category
    // Source: IOM (Institute of Medicine) guidelines
    double minGain, maxGain;

    if (prePregnancyBmi < 18.5) {
      // Underweight
      minGain = weekNumber * 0.5;
      maxGain = weekNumber * 0.7;
    } else if (prePregnancyBmi < 25) {
      // Normal weight
      minGain = weekNumber * 0.4;
      maxGain = weekNumber * 0.6;
    } else if (prePregnancyBmi < 30) {
      // Overweight
      minGain = weekNumber * 0.3;
      maxGain = weekNumber * 0.4;
    } else {
      // Obese
      minGain = weekNumber * 0.2;
      maxGain = weekNumber * 0.3;
    }

    if (gain < minGain) return 'Below recommended range';
    if (gain > maxGain) return 'Above recommended range';
    return 'Within healthy range';
  }
}
