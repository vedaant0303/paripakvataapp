class DietPlan {
  final String? id;
  final String userId;
  final String profileId;
  final String planName;
  final String? description;
  final int durationDays;
  final int totalCalories;
  final int proteinG;
  final int carbsG;
  final int fatsG;
  final Map<String, dynamic>? specialNutrients;
  final Map<String, dynamic> dailyMeals;
  final DateTime? createdAt;
  final bool isActive;

  DietPlan({
    this.id,
    required this.userId,
    required this.profileId,
    required this.planName,
    this.description,
    this.durationDays = 15,
    required this.totalCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.specialNutrients,
    required this.dailyMeals,
    this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'profile_id': profileId,
      'plan_name': planName,
      'description': description,
      'duration_days': durationDays,
      'total_calories': totalCalories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fats_g': fatsG,
      'special_nutrients': specialNutrients,
      'daily_meals': dailyMeals,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      'is_active': isActive,
    };
  }

  factory DietPlan.fromJson(Map<String, dynamic> json) {
    return DietPlan(
      id: json['id'],
      userId: json['user_id'],
      profileId: json['profile_id'],
      planName: json['plan_name'],
      description: json['description'],
      durationDays: json['duration_days'] ?? 15,
      totalCalories: json['total_calories'],
      proteinG: json['protein_g'],
      carbsG: json['carbs_g'],
      fatsG: json['fats_g'],
      specialNutrients: json['special_nutrients'],
      dailyMeals: Map<String, dynamic>.from(json['daily_meals']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      isActive: json['is_active'] ?? true,
    );
  }
}

class DailyMeal {
  final String? id;
  final String userId;
  final String dietPlanId;
  final DateTime date;
  final int dayNumber;
  final String mealType;
  final String foodName;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatsG;
  final String? quantity;
  final bool isCompleted;
  final DateTime? createdAt;

  DailyMeal({
    this.id,
    required this.userId,
    required this.dietPlanId,
    required this.date,
    required this.dayNumber,
    required this.mealType,
    required this.foodName,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatsG,
    this.quantity,
    this.isCompleted = false,
    this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'diet_plan_id': dietPlanId,
      'date': date.toIso8601String().split('T')[0],
      'day_number': dayNumber,
      'meal_type': mealType,
      'food_name': foodName,
      'calories': calories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fats_g': fatsG,
      'quantity': quantity,
      'is_completed': isCompleted,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  factory DailyMeal.fromJson(Map<String, dynamic> json) {
    return DailyMeal(
      id: json['id'],
      userId: json['user_id'],
      dietPlanId: json['diet_plan_id'],
      date: DateTime.parse(json['date']),
      dayNumber: json['day_number'],
      mealType: json['meal_type'],
      foodName: json['food_name'],
      calories: json['calories'],
      proteinG: (json['protein_g'] as num).toDouble(),
      carbsG: (json['carbs_g'] as num).toDouble(),
      fatsG: (json['fats_g'] as num).toDouble(),
      quantity: json['quantity'],
      isCompleted: json['is_completed'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }
}
