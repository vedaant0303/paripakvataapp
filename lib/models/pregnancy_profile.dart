class PregnancyProfile {
  final String id;
  final String userId;
  final DateTime dueDate;
  final DateTime lastMenstrualPeriod;
  final DateTime? conceptionDate;
  final double? prePregnancyWeight;
  final double? prePregnancyBmi;
  final String? bloodType;
  final String? complications;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  PregnancyProfile({
    required this.id,
    required this.userId,
    required this.dueDate,
    required this.lastMenstrualPeriod,
    this.conceptionDate,
    this.prePregnancyWeight,
    this.prePregnancyBmi,
    this.bloodType,
    this.complications,
    this.notes,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  // Calculate current week of pregnancy
  int get currentWeek {
    final now = DateTime.now();
    final daysSinceLMP = now.difference(lastMenstrualPeriod).inDays;
    return (daysSinceLMP / 7).floor() + 1;
  }

  // Calculate days until due date
  int get daysUntilDue {
    final now = DateTime.now();
    return dueDate.difference(now).inDays;
  }

  // Get current trimester (1, 2, or 3)
  int get currentTrimester {
    final week = currentWeek;
    if (week <= 13) return 1;
    if (week <= 27) return 2;
    return 3;
  }

  // Calculate progress percentage
  double get progressPercentage {
    final totalDays = 280; // 40 weeks
    final daysPassed = DateTime.now().difference(lastMenstrualPeriod).inDays;
    return (daysPassed / totalDays * 100).clamp(0, 100);
  }

  // Check if overdue
  bool get isOverdue {
    return DateTime.now().isAfter(dueDate);
  }

  factory PregnancyProfile.fromJson(Map<String, dynamic> json) {
    return PregnancyProfile(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      dueDate: DateTime.parse(json['due_date'] as String),
      lastMenstrualPeriod:
          DateTime.parse(json['last_menstrual_period'] as String),
      conceptionDate: json['conception_date'] != null
          ? DateTime.parse(json['conception_date'] as String)
          : null,
      prePregnancyWeight: json['pre_pregnancy_weight'] != null
          ? (json['pre_pregnancy_weight'] as num).toDouble()
          : null,
      prePregnancyBmi: json['pre_pregnancy_bmi'] != null
          ? (json['pre_pregnancy_bmi'] as num).toDouble()
          : null,
      bloodType: json['blood_type'] as String?,
      complications: json['complications'] as String?,
      notes: json['notes'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'due_date': dueDate.toIso8601String().split('T')[0],
      'last_menstrual_period':
          lastMenstrualPeriod.toIso8601String().split('T')[0],
      'conception_date': conceptionDate?.toIso8601String().split('T')[0],
      'pre_pregnancy_weight': prePregnancyWeight,
      'pre_pregnancy_bmi': prePregnancyBmi,
      'blood_type': bloodType,
      'complications': complications,
      'notes': notes,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  PregnancyProfile copyWith({
    String? id,
    String? userId,
    DateTime? dueDate,
    DateTime? lastMenstrualPeriod,
    DateTime? conceptionDate,
    double? prePregnancyWeight,
    double? prePregnancyBmi,
    String? bloodType,
    String? complications,
    String? notes,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PregnancyProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      dueDate: dueDate ?? this.dueDate,
      lastMenstrualPeriod: lastMenstrualPeriod ?? this.lastMenstrualPeriod,
      conceptionDate: conceptionDate ?? this.conceptionDate,
      prePregnancyWeight: prePregnancyWeight ?? this.prePregnancyWeight,
      prePregnancyBmi: prePregnancyBmi ?? this.prePregnancyBmi,
      bloodType: bloodType ?? this.bloodType,
      complications: complications ?? this.complications,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
