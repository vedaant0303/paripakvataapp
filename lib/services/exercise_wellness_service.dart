import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/workout_session.dart';
import '../models/hydration_log.dart';
import '../models/wellness_goal.dart';
import '../models/exercise_recommendation.dart';

class ExerciseWellnessService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  // ===== Wellness Goals =====

  Future<WellnessGoal?> getWellnessGoal() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('wellness_goals')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (response == null) return null;
      return WellnessGoal.fromJson(response);
    } catch (e) {
      print('Error getting wellness goal: $e');
      return null;
    }
  }

  Future<WellnessGoal> createOrUpdateWellnessGoal({
    int? dailyWaterGoalMl,
    int? weeklyWorkoutGoal,
    List<String>? preferredWorkoutTimes,
    String? fitnessLevel,
    List<String>? healthConditions,
    bool? isPregnant,
    bool? isMenstruating,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final existing = await getWellnessGoal();
      final now = DateTime.now();

      final data = {
        'user_id': userId,
        'daily_water_goal_ml':
            dailyWaterGoalMl ?? existing?.dailyWaterGoalMl ?? 2000,
        'weekly_workout_goal':
            weeklyWorkoutGoal ?? existing?.weeklyWorkoutGoal ?? 3,
        'preferred_workout_times':
            preferredWorkoutTimes ?? existing?.preferredWorkoutTimes,
        'fitness_level': fitnessLevel ?? existing?.fitnessLevel,
        'health_conditions': healthConditions ?? existing?.healthConditions,
        'is_pregnant': isPregnant ?? existing?.isPregnant ?? false,
        'is_menstruating': isMenstruating ?? existing?.isMenstruating ?? false,
        'updated_at': now.toIso8601String(),
      };

      if (existing == null) {
        data['id'] = _uuid.v4();
        data['created_at'] = now.toIso8601String();
      }

      final response =
          await _supabase.from('wellness_goals').upsert(data).select().single();

      return WellnessGoal.fromJson(response);
    } catch (e) {
      print('Error creating/updating wellness goal: $e');
      rethrow;
    }
  }

  // ===== Workout Sessions =====

  Future<List<WorkoutSession>> getWorkoutSessions(
      {DateTime? startDate, DateTime? endDate}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var selectQuery =
          _supabase.from('workout_sessions').select().eq('user_id', userId);

      if (startDate != null) {
        selectQuery = selectQuery.gte(
            'workout_date', startDate.toIso8601String().split('T')[0]);
      }
      if (endDate != null) {
        selectQuery = selectQuery.lte(
            'workout_date', endDate.toIso8601String().split('T')[0]);
      }

      final response = await selectQuery
          .order('workout_date', ascending: false)
          .order('workout_time', ascending: false);
      return (response as List).map((e) => WorkoutSession.fromJson(e)).toList();
    } catch (e) {
      print('Error getting workout sessions: $e');
      return [];
    }
  }

  Future<List<WorkoutSession>> getTodayWorkouts() async {
    final today = DateTime.now();
    return getWorkoutSessions(
      startDate: DateTime(today.year, today.month, today.day),
      endDate: DateTime(today.year, today.month, today.day),
    );
  }

  Future<Map<String, dynamic>> getWeeklyWorkoutSummary() async {
    try {
      final now = DateTime.now();
      final weekStart = now.subtract(Duration(days: now.weekday - 1));
      final workouts = await getWorkoutSessions(
        startDate: DateTime(weekStart.year, weekStart.month, weekStart.day),
        endDate: now,
      );

      int totalWorkouts = workouts.length;
      int totalMinutes = workouts.fold(0, (sum, w) => sum + w.durationMinutes);
      int totalCalories =
          workouts.fold(0, (sum, w) => sum + w.estimatedCalories);

      final goal = await getWellnessGoal();
      final weeklyGoal = goal?.weeklyWorkoutGoal ?? 3;

      return {
        'totalWorkouts': totalWorkouts,
        'totalMinutes': totalMinutes,
        'totalCalories': totalCalories,
        'weeklyGoal': weeklyGoal,
        'goalProgress': totalWorkouts / weeklyGoal,
        'goalMet': totalWorkouts >= weeklyGoal,
      };
    } catch (e) {
      print('Error getting weekly summary: $e');
      return {
        'totalWorkouts': 0,
        'totalMinutes': 0,
        'totalCalories': 0,
        'weeklyGoal': 3,
        'goalProgress': 0.0,
        'goalMet': false,
      };
    }
  }

  Future<WorkoutSession> logWorkout({
    required String workoutType,
    required int durationMinutes,
    required String intensity,
    int? caloriesBurned,
    String? notes,
    DateTime? workoutDate,
    String? workoutTime,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();
      final date = workoutDate ?? now;
      final time = workoutTime ??
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      // Calculate calories if not provided
      int calories = caloriesBurned ??
          await calculateCaloriesBurned(
              workoutType, durationMinutes, intensity);

      final data = {
        'id': _uuid.v4(),
        'user_id': userId,
        'workout_type': workoutType,
        'duration_minutes': durationMinutes,
        'intensity': intensity,
        'calories_burned': calories,
        'notes': notes,
        'workout_date': date.toIso8601String().split('T')[0],
        'workout_time': time,
        'created_at': now.toIso8601String(),
      };

      final response = await _supabase
          .from('workout_sessions')
          .insert(data)
          .select()
          .single();

      return WorkoutSession.fromJson(response);
    } catch (e) {
      print('Error logging workout: $e');
      rethrow;
    }
  }

  Future<int> calculateCaloriesBurned(
      String workoutType, int durationMinutes, String intensity) async {
    try {
      // Try to get calories from recommendations
      final recommendation = await _supabase
          .from('exercise_recommendations')
          .select()
          .eq('workout_type', workoutType)
          .maybeSingle();

      double caloriesPerMinute;
      if (recommendation != null &&
          recommendation['calories_per_minute'] != null) {
        caloriesPerMinute =
            (recommendation['calories_per_minute'] as num).toDouble();

        // Adjust for intensity
        switch (intensity.toLowerCase()) {
          case 'low':
            caloriesPerMinute *= 0.8;
            break;
          case 'high':
            caloriesPerMinute *= 1.2;
            break;
          default: // moderate
            break;
        }
      } else {
        // Fallback calculation based on intensity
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
      }

      return (durationMinutes * caloriesPerMinute).round();
    } catch (e) {
      print('Error calculating calories: $e');
      // Fallback calculation
      double baseCalories;
      switch (intensity.toLowerCase()) {
        case 'low':
          baseCalories = 3.0;
          break;
        case 'moderate':
          baseCalories = 5.0;
          break;
        case 'high':
          baseCalories = 7.0;
          break;
        default:
          baseCalories = 4.0;
      }
      return (durationMinutes * baseCalories).round();
    }
  }

  Future<void> deleteWorkout(String workoutId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('workout_sessions')
          .delete()
          .eq('id', workoutId)
          .eq('user_id', userId);
    } catch (e) {
      print('Error deleting workout: $e');
      rethrow;
    }
  }

  // ===== Hydration Logs =====

  Future<List<HydrationLog>> getHydrationLogs({DateTime? date}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final targetDate = date ?? DateTime.now();
      final dateStr = targetDate.toIso8601String().split('T')[0];

      final response = await _supabase
          .from('hydration_logs')
          .select()
          .eq('user_id', userId)
          .eq('log_date', dateStr)
          .order('log_time', ascending: true);

      return (response as List).map((e) => HydrationLog.fromJson(e)).toList();
    } catch (e) {
      print('Error getting hydration logs: $e');
      return [];
    }
  }

  Future<int> getTodayHydration() async {
    try {
      final logs = await getHydrationLogs();
      return logs.fold<int>(0, (sum, log) => sum + log.amountMl);
    } catch (e) {
      print('Error getting today hydration: $e');
      return 0;
    }
  }

  Future<Map<String, dynamic>> getHydrationProgress() async {
    try {
      final totalMl = await getTodayHydration();
      final goal = await getWellnessGoal();
      final goalMl = goal?.recommendedWaterIntake ?? 2000;

      return {
        'currentMl': totalMl,
        'goalMl': goalMl,
        'progress': totalMl / goalMl,
        'goalMet': totalMl >= goalMl,
        'remainingMl': goalMl - totalMl > 0 ? goalMl - totalMl : 0,
      };
    } catch (e) {
      print('Error getting hydration progress: $e');
      return {
        'currentMl': 0,
        'goalMl': 2000,
        'progress': 0.0,
        'goalMet': false,
        'remainingMl': 2000,
      };
    }
  }

  Future<HydrationLog> logWater(int amountMl) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();
      final timeStr =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

      final data = {
        'id': _uuid.v4(),
        'user_id': userId,
        'amount_ml': amountMl,
        'log_date': now.toIso8601String().split('T')[0],
        'log_time': timeStr,
        'created_at': now.toIso8601String(),
      };

      final response =
          await _supabase.from('hydration_logs').insert(data).select().single();

      return HydrationLog.fromJson(response);
    } catch (e) {
      print('Error logging water: $e');
      rethrow;
    }
  }

  Future<void> deleteHydrationLog(String logId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('hydration_logs')
          .delete()
          .eq('id', logId)
          .eq('user_id', userId);
    } catch (e) {
      print('Error deleting hydration log: $e');
      rethrow;
    }
  }

  // ===== Exercise Recommendations =====

  Future<List<ExerciseRecommendation>> getRecommendations({
    bool? filterByPregnancy,
    bool? filterByPeriod,
    String? category,
  }) async {
    try {
      var query = _supabase.from('exercise_recommendations').select();

      // Apply pregnancy filter if needed
      if (filterByPregnancy != null && filterByPregnancy) {
        query = query.eq('suitable_for_pregnancy', true);
      }

      // Apply period filter if needed
      if (filterByPeriod != null && filterByPeriod) {
        query = query.eq('suitable_during_period', true);
      }

      // Apply category filter if needed
      if (category != null) {
        query = query.eq('category', category);
      }

      final response = await query;
      return (response as List)
          .map((e) => ExerciseRecommendation.fromJson(e))
          .toList();
    } catch (e) {
      print('Error getting recommendations: $e');
      return [];
    }
  }

  Future<List<ExerciseRecommendation>> getPersonalizedRecommendations() async {
    try {
      final goal = await getWellnessGoal();
      if (goal == null) {
        return getRecommendations();
      }

      return getRecommendations(
        filterByPregnancy: goal.isPregnant ? true : null,
        filterByPeriod: goal.isMenstruating ? true : null,
      );
    } catch (e) {
      print('Error getting personalized recommendations: $e');
      return [];
    }
  }

  // ===== Integration with Diet Planner =====

  Future<Map<String, dynamic>> getCalorieBalance() async {
    try {
      final todayWorkouts = await getTodayWorkouts();
      final caloriesBurned =
          todayWorkouts.fold(0, (sum, w) => sum + w.estimatedCalories);

      return {
        'caloriesBurned': caloriesBurned,
        'workoutsCount': todayWorkouts.length,
      };
    } catch (e) {
      print('Error getting calorie balance: $e');
      return {
        'caloriesBurned': 0,
        'workoutsCount': 0,
      };
    }
  }
}
