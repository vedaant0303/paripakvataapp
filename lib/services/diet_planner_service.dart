import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/health_profile.dart';
import '../models/diet_plan.dart';
import 'gemini_service.dart';

class DietPlannerService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final GeminiService _geminiService = GeminiService();

  // Get current active health profile
  Future<HealthProfile?> getCurrentProfile() async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final response = await _supabase
          .from('womens_health_profiles')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(1);

      if (response.isEmpty) return null;

      final profile = HealthProfile.fromJson(response[0]);

      // Check if profile is expired
      if (profile.isExpired) return null;

      return profile;
    } catch (e) {
      print('Error getting current profile: $e');
      return null;
    }
  }

  // Create new health profile
  Future<HealthProfile> createProfile(HealthProfile profile) async {
    final userId = _supabase.auth.currentUser!.id;
    final profileData = profile.copyWith(userId: userId).toJson();

    final response = await _supabase
        .from('womens_health_profiles')
        .insert(profileData)
        .select()
        .single();

    return HealthProfile.fromJson(response);
  }

  // Generate and save diet plan
  Future<DietPlan> generateAndSaveDietPlan(HealthProfile profile) async {
    // Generate diet plan using AI
    final aiPlan = await _geminiService.generateDietPlan(
      name: profile.name,
      age: profile.age,
      heightCm: profile.heightCm,
      weightKg: profile.weightKg,
      bmi: profile.bmi,
      menstrualCycleStatus: profile.menstrualCycleStatus,
      isPregnant: profile.isPregnant,
      isBreastfeeding: profile.isBreastfeeding,
      hormonalDisorders: profile.hormonalDisorders,
      dietType: profile.dietType,
      cuisinePreference: profile.cuisinePreference,
    );

    // Create diet plan object
    final dietPlan = DietPlan(
      userId: profile.userId,
      profileId: profile.id!,
      planName: aiPlan['plan_name'] ?? '15-Day Women\'s Health Plan',
      description: aiPlan['description'],
      durationDays: 15,
      totalCalories: aiPlan['total_daily_calories'] ?? 1800,
      proteinG: aiPlan['daily_protein_g'] ?? 60,
      carbsG: aiPlan['daily_carbs_g'] ?? 200,
      fatsG: aiPlan['daily_fats_g'] ?? 50,
      specialNutrients: aiPlan['special_nutrients'],
      dailyMeals: aiPlan['days'] ?? {},
    );

    // Save to database
    final response = await _supabase
        .from('womens_diet_plans')
        .insert(dietPlan.toJson())
        .select()
        .single();

    return DietPlan.fromJson(response);
  }

  // Get active diet plan
  Future<DietPlan?> getActiveDietPlan() async {
    try {
      final userId = _supabase.auth.currentUser!.id;

      final response = await _supabase
          .from('womens_diet_plans')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1);

      if (response.isEmpty) return null;

      return DietPlan.fromJson(response[0]);
    } catch (e) {
      print('Error getting active diet plan: $e');
      return null;
    }
  }

  // Get meals for a specific day
  List<Map<String, dynamic>> getMealsForDay(DietPlan plan, int dayNumber) {
    final dayKey = 'day_$dayNumber';
    final dayMeals = plan.dailyMeals[dayKey];

    if (dayMeals == null) return [];

    List<Map<String, dynamic>> allMeals = [];

    // Organize meals by type
    final mealTypes = [
      'breakfast',
      'mid_morning',
      'lunch',
      'evening_snack',
      'dinner'
    ];

    for (var mealType in mealTypes) {
      if (dayMeals[mealType] != null) {
        try {
          final mealData = dayMeals[mealType];

          // Handle if it's a List
          if (mealData is List) {
            for (var meal in mealData) {
              if (meal is Map) {
                final mealMap = Map<String, dynamic>.from(meal);
                allMeals.add({
                  'meal_type': _formatMealType(mealType),
                  'food': mealMap['food'] ?? 'Unknown',
                  'quantity': mealMap['quantity'] ?? 'As needed',
                  'calories': mealMap['calories'] ?? 0,
                  'protein': mealMap['protein'] ?? 0,
                  'carbs': mealMap['carbs'] ?? 0,
                  'fats': mealMap['fats'] ?? 0,
                });
              }
            }
          }
          // Handle if it's a single Map
          else if (mealData is Map) {
            final mealMap = Map<String, dynamic>.from(mealData);
            allMeals.add({
              'meal_type': _formatMealType(mealType),
              'food': mealMap['food'] ?? 'Unknown',
              'quantity': mealMap['quantity'] ?? 'As needed',
              'calories': mealMap['calories'] ?? 0,
              'protein': mealMap['protein'] ?? 0,
              'carbs': mealMap['carbs'] ?? 0,
              'fats': mealMap['fats'] ?? 0,
            });
          }
        } catch (e) {
          print('Error parsing meal type $mealType: $e');
        }
      }
    }

    return allMeals;
  }

  String _formatMealType(String mealType) {
    switch (mealType) {
      case 'breakfast':
        return 'Breakfast';
      case 'mid_morning':
        return 'Mid-Morning Snack';
      case 'lunch':
        return 'Lunch';
      case 'evening_snack':
        return 'Evening Snack';
      case 'dinner':
        return 'Dinner';
      default:
        return mealType;
    }
  }

  // Delete profile and associated plans
  Future<void> deleteProfile(String profileId) async {
    // Delete associated diet plans first
    await _supabase
        .from('womens_diet_plans')
        .delete()
        .eq('profile_id', profileId);

    // Delete profile
    await _supabase.from('womens_health_profiles').delete().eq('id', profileId);
  }
}

// Extension to add copyWith method to HealthProfile
extension HealthProfileCopyWith on HealthProfile {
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
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      profileExpiresAt: profileExpiresAt ?? this.profileExpiresAt,
    );
  }
}
