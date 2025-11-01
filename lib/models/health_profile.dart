class HealthProfile {
  final String? id;
  final String userId;
  final String name;
  final int age;
  final double heightCm;
  final double weightKg;
  final double bmi;
  final String menstrualCycleStatus;
  final bool isPregnant;
  final bool isBreastfeeding;
  final List<String> hormonalDisorders;
  final String dietType; // vegetarian, non_vegetarian, vegan, eggetarian
  final String cuisinePreference; // indian, italian, chinese, etc.
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? profileExpiresAt;

  HealthProfile({
    this.id,
    required this.userId,
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.bmi,
    required this.menstrualCycleStatus,
    this.isPregnant = false,
    this.isBreastfeeding = false,
    this.hormonalDisorders = const [],
    this.dietType = 'vegetarian',
    this.cuisinePreference = 'indian',
    this.createdAt,
    this.updatedAt,
    this.profileExpiresAt,
  });

  bool get isExpired {
    if (profileExpiresAt == null) return false;
    return DateTime.now().isAfter(profileExpiresAt!);
  }

  int get daysRemaining {
    if (profileExpiresAt == null) return 0;
    final diff = profileExpiresAt!.difference(DateTime.now());
    return diff.inDays < 0 ? 0 : diff.inDays;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'name': name,
      'age': age,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'bmi': bmi,
      'menstrual_cycle_status': menstrualCycleStatus,
      'is_pregnant': isPregnant,
      'is_breastfeeding': isBreastfeeding,
      'hormonal_disorders': hormonalDisorders,
      'diet_type': dietType,
      'cuisine_preference': cuisinePreference,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (profileExpiresAt != null)
        'profile_expires_at': profileExpiresAt!.toIso8601String(),
    };
  }

  factory HealthProfile.fromJson(Map<String, dynamic> json) {
    return HealthProfile(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      age: json['age'],
      heightCm: (json['height_cm'] as num).toDouble(),
      weightKg: (json['weight_kg'] as num).toDouble(),
      bmi: (json['bmi'] as num).toDouble(),
      menstrualCycleStatus: json['menstrual_cycle_status'],
      isPregnant: json['is_pregnant'] ?? false,
      isBreastfeeding: json['is_breastfeeding'] ?? false,
      hormonalDisorders: json['hormonal_disorders'] != null
          ? List<String>.from(json['hormonal_disorders'])
          : [],
      dietType: json['diet_type'] ?? 'vegetarian',
      cuisinePreference: json['cuisine_preference'] ?? 'indian',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      profileExpiresAt: json['profile_expires_at'] != null
          ? DateTime.parse(json['profile_expires_at'])
          : null,
    );
  }

  HealthProfile copyWith({
    String? id,
    String? userId,
    String? name,
    int? age,
    double? heightCm,
    double? weightKg,
    double? bmi,
    String? menstrualCycleStatus,
    bool? isPregnant,
    bool? isBreastfeeding,
    List<String>? hormonalDisorders,
    String? dietType,
    String? cuisinePreference,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? profileExpiresAt,
  }) {
    return HealthProfile(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bmi: bmi ?? this.bmi,
      menstrualCycleStatus: menstrualCycleStatus ?? this.menstrualCycleStatus,
      isPregnant: isPregnant ?? this.isPregnant,
      isBreastfeeding: isBreastfeeding ?? this.isBreastfeeding,
      hormonalDisorders: hormonalDisorders ?? this.hormonalDisorders,
      dietType: dietType ?? this.dietType,
      cuisinePreference: cuisinePreference ?? this.cuisinePreference,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profileExpiresAt: profileExpiresAt ?? this.profileExpiresAt,
    );
  }

  static double calculateBMI(double heightCm, double weightKg) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }
}
