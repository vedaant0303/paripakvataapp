import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pregnancy_profile.dart';
import '../models/weight_tracking.dart';
import '../models/contraction.dart';
import '../models/kick_count.dart';
import '../models/prenatal_appointment.dart';

class PregnancyTrackerService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // ========== PREGNANCY PROFILE OPERATIONS ==========

  /// Get the current active pregnancy profile
  Future<PregnancyProfile?> getActiveProfile() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return null;

      final response = await _supabase
          .from('pregnancy_profiles')
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .maybeSingle();

      if (response == null) return null;
      return PregnancyProfile.fromJson(response);
    } catch (e) {
      print('Error getting active profile: $e');
      return null;
    }
  }

  /// Create a new pregnancy profile
  Future<PregnancyProfile?> createProfile({
    required DateTime dueDate,
    required DateTime lastMenstrualPeriod,
    DateTime? conceptionDate,
    double? prePregnancyWeight,
    double? prePregnancyBmi,
    String? bloodType,
    String? complications,
    String? notes,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Deactivate any existing active profiles
      await _supabase
          .from('pregnancy_profiles')
          .update({'is_active': false})
          .eq('user_id', userId)
          .eq('is_active', true);

      final data = {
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
        'is_active': true,
      };

      final response = await _supabase
          .from('pregnancy_profiles')
          .insert(data)
          .select()
          .single();

      return PregnancyProfile.fromJson(response);
    } catch (e) {
      print('Error creating pregnancy profile: $e');
      return null;
    }
  }

  /// Update pregnancy profile
  Future<bool> updateProfile(
      String profileId, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      await _supabase
          .from('pregnancy_profiles')
          .update(updates)
          .eq('id', profileId);

      return true;
    } catch (e) {
      print('Error updating pregnancy profile: $e');
      return false;
    }
  }

  /// Mark pregnancy as complete (e.g., after delivery)
  Future<bool> completePregnancy(String profileId) async {
    return await updateProfile(profileId, {'is_active': false});
  }

  // ========== WEIGHT TRACKING OPERATIONS ==========

  /// Log weight for current week
  Future<WeightTracking?> logWeight({
    required String pregnancyId,
    required int weekNumber,
    required double weight,
    String? notes,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'pregnancy_id': pregnancyId,
        'user_id': userId,
        'week_number': weekNumber,
        'weight': weight,
        'recorded_at': DateTime.now().toIso8601String(),
        'notes': notes,
      };

      final response = await _supabase
          .from('pregnancy_weight_tracking')
          .insert(data)
          .select()
          .single();

      return WeightTracking.fromJson(response);
    } catch (e) {
      print('Error logging weight: $e');
      return null;
    }
  }

  /// Get all weight tracking records for a pregnancy
  Future<List<WeightTracking>> getWeightHistory(String pregnancyId) async {
    try {
      final response = await _supabase
          .from('pregnancy_weight_tracking')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .order('week_number', ascending: true);

      return (response as List)
          .map((item) => WeightTracking.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting weight history: $e');
      return [];
    }
  }

  /// Get latest weight entry
  Future<WeightTracking?> getLatestWeight(String pregnancyId) async {
    try {
      final response = await _supabase
          .from('pregnancy_weight_tracking')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .order('week_number', ascending: false)
          .limit(1)
          .maybeSingle();

      if (response == null) return null;
      return WeightTracking.fromJson(response);
    } catch (e) {
      print('Error getting latest weight: $e');
      return null;
    }
  }

  // ========== CONTRACTION TRACKING OPERATIONS ==========

  /// Start a new contraction
  Future<Contraction?> startContraction({
    required String pregnancyId,
    String? intensity,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'pregnancy_id': pregnancyId,
        'user_id': userId,
        'start_time': DateTime.now().toIso8601String(),
        'intensity': intensity,
      };

      final response =
          await _supabase.from('contractions').insert(data).select().single();

      return Contraction.fromJson(response);
    } catch (e) {
      print('Error starting contraction: $e');
      return null;
    }
  }

  /// End a contraction
  Future<Contraction?> endContraction(String contractionId) async {
    try {
      final endTime = DateTime.now();

      // Get the contraction to calculate duration
      final contractionResponse = await _supabase
          .from('contractions')
          .select()
          .eq('id', contractionId)
          .single();

      final contraction = Contraction.fromJson(contractionResponse);
      final durationSeconds =
          endTime.difference(contraction.startTime).inSeconds;

      final response = await _supabase
          .from('contractions')
          .update({
            'end_time': endTime.toIso8601String(),
            'duration_seconds': durationSeconds,
          })
          .eq('id', contractionId)
          .select()
          .single();

      return Contraction.fromJson(response);
    } catch (e) {
      print('Error ending contraction: $e');
      return null;
    }
  }

  /// Get contractions from the last 24 hours
  Future<List<Contraction>> getRecentContractions(String pregnancyId,
      {int hours = 24}) async {
    try {
      final cutoffTime = DateTime.now().subtract(Duration(hours: hours));

      final response = await _supabase
          .from('contractions')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .gte('start_time', cutoffTime.toIso8601String())
          .order('start_time', ascending: false);

      return (response as List)
          .map((item) => Contraction.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting recent contractions: $e');
      return [];
    }
  }

  /// Delete a contraction
  Future<bool> deleteContraction(String contractionId) async {
    try {
      await _supabase.from('contractions').delete().eq('id', contractionId);
      return true;
    } catch (e) {
      print('Error deleting contraction: $e');
      return false;
    }
  }

  /// Check if contractions indicate active labor
  Future<Map<String, dynamic>> analyzeContractions(String pregnancyId) async {
    final contractions = await getRecentContractions(pregnancyId, hours: 2);

    if (contractions.length < 3) {
      return {
        'isActiveLabor': false,
        'message': 'Not enough contractions to analyze. Continue monitoring.',
      };
    }

    // Calculate average frequency and duration
    int totalDuration = 0;
    double totalFrequency = 0;
    int frequencyCount = 0;

    for (int i = 0; i < contractions.length; i++) {
      if (contractions[i].durationSeconds != null) {
        totalDuration += contractions[i].durationSeconds!;
      }

      if (i < contractions.length - 1) {
        final frequency = Contraction.calculateFrequency(
          contractions[i],
          contractions[i + 1],
        );
        if (frequency != null) {
          totalFrequency += frequency;
          frequencyCount++;
        }
      }
    }

    final avgDuration = totalDuration / contractions.length;
    final avgFrequency =
        frequencyCount > 0 ? totalFrequency / frequencyCount : 0;

    // Active labor criteria: contractions 5 minutes or less apart, lasting 60+ seconds
    final isActiveLabor = avgFrequency <= 5 && avgDuration >= 60;

    return {
      'isActiveLabor': isActiveLabor,
      'averageDuration': avgDuration.round(),
      'averageFrequency': avgFrequency.round(),
      'contractionCount': contractions.length,
      'message': isActiveLabor
          ? '⚠️ ACTIVE LABOR PATTERN DETECTED!\nContractions are ${avgFrequency.round()} minutes apart, lasting ${avgDuration.round()} seconds.\n\nContact your healthcare provider or go to the hospital!'
          : 'Continue monitoring. Contractions are ${avgFrequency.round()} minutes apart, lasting ${avgDuration.round()} seconds.',
    };
  }

  // ========== KICK COUNT OPERATIONS ==========

  /// Get or create today's kick count
  Future<KickCount?> getTodayKickCount(String pregnancyId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await _supabase
          .from('kick_counts')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .eq('date', today)
          .maybeSingle();

      if (response != null) {
        return KickCount.fromJson(response);
      }

      // Create new kick count for today
      final newData = {
        'pregnancy_id': pregnancyId,
        'user_id': userId,
        'date': today,
        'kick_count': 0,
      };

      final newResponse =
          await _supabase.from('kick_counts').insert(newData).select().single();

      return KickCount.fromJson(newResponse);
    } catch (e) {
      print('Error getting today kick count: $e');
      return null;
    }
  }

  /// Increment kick count
  Future<KickCount?> incrementKickCount(
      String kickCountId, int currentCount) async {
    try {
      final response = await _supabase
          .from('kick_counts')
          .update({'kick_count': currentCount + 1})
          .eq('id', kickCountId)
          .select()
          .single();

      return KickCount.fromJson(response);
    } catch (e) {
      print('Error incrementing kick count: $e');
      return null;
    }
  }

  /// Complete 10-kick test
  Future<KickCount?> complete10KickTest(
    String kickCountId,
    int timeInMinutes,
  ) async {
    try {
      final response = await _supabase
          .from('kick_counts')
          .update({
            'kick_count': 10,
            'time_to_ten_kicks_minutes': timeInMinutes,
          })
          .eq('id', kickCountId)
          .select()
          .single();

      return KickCount.fromJson(response);
    } catch (e) {
      print('Error completing 10-kick test: $e');
      return null;
    }
  }

  /// Get kick count history
  Future<List<KickCount>> getKickCountHistory(String pregnancyId,
      {int days = 30}) async {
    try {
      final cutoffDate = DateTime.now()
          .subtract(Duration(days: days))
          .toIso8601String()
          .split('T')[0];

      final response = await _supabase
          .from('kick_counts')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .gte('date', cutoffDate)
          .order('date', ascending: false);

      return (response as List)
          .map((item) => KickCount.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting kick count history: $e');
      return [];
    }
  }

  // ========== PRENATAL APPOINTMENT OPERATIONS ==========

  /// Create prenatal appointment
  Future<PrenatalAppointment?> createAppointment({
    required String pregnancyId,
    required String appointmentType,
    required DateTime appointmentDate,
    required String appointmentTime,
    String? doctorName,
    String? location,
    int? weekNumber,
    List<String>? testsPlanned,
    String? notes,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        'pregnancy_id': pregnancyId,
        'user_id': userId,
        'appointment_type': appointmentType,
        'appointment_date': appointmentDate.toIso8601String().split('T')[0],
        'appointment_time': appointmentTime,
        'doctor_name': doctorName,
        'location': location,
        'week_number': weekNumber,
        'tests_planned': testsPlanned,
        'notes': notes,
        'reminder_enabled': true,
      };

      final response = await _supabase
          .from('prenatal_appointments')
          .insert(data)
          .select()
          .single();

      return PrenatalAppointment.fromJson(response);
    } catch (e) {
      print('Error creating prenatal appointment: $e');
      return null;
    }
  }

  /// Get upcoming prenatal appointments
  Future<List<PrenatalAppointment>> getUpcomingAppointments(
      String pregnancyId) async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await _supabase
          .from('prenatal_appointments')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .eq('completed', false)
          .gte('appointment_date', today)
          .order('appointment_date', ascending: true);

      return (response as List)
          .map((item) => PrenatalAppointment.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting upcoming appointments: $e');
      return [];
    }
  }

  /// Get all prenatal appointments
  Future<List<PrenatalAppointment>> getAllAppointments(
      String pregnancyId) async {
    try {
      final response = await _supabase
          .from('prenatal_appointments')
          .select()
          .eq('pregnancy_id', pregnancyId)
          .order('appointment_date', ascending: false);

      return (response as List)
          .map((item) => PrenatalAppointment.fromJson(item))
          .toList();
    } catch (e) {
      print('Error getting all appointments: $e');
      return [];
    }
  }

  /// Update appointment
  Future<bool> updateAppointment(
      String appointmentId, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      await _supabase
          .from('prenatal_appointments')
          .update(updates)
          .eq('id', appointmentId);

      return true;
    } catch (e) {
      print('Error updating appointment: $e');
      return false;
    }
  }

  /// Mark appointment as completed
  Future<bool> completeAppointment(String appointmentId) async {
    return await updateAppointment(appointmentId, {'completed': true});
  }

  /// Delete appointment
  Future<bool> deleteAppointment(String appointmentId) async {
    try {
      await _supabase
          .from('prenatal_appointments')
          .delete()
          .eq('id', appointmentId);
      return true;
    } catch (e) {
      print('Error deleting appointment: $e');
      return false;
    }
  }

  // ========== WEEKLY PREGNANCY INFO (DATABASE-DRIVEN) ==========

  /// Get weekly pregnancy information from database
  Future<Map<String, dynamic>?> getWeeklyInfo(int weekNumber) async {
    try {
      final response = await _supabase
          .from('weekly_pregnancy_info')
          .select()
          .eq('week_number', weekNumber)
          .maybeSingle();

      return response;
    } catch (e) {
      print('Error getting weekly info: $e');
      return null;
    }
  }

  /// Get all weekly pregnancy information (for caching or offline use)
  Future<List<Map<String, dynamic>>> getAllWeeklyInfo() async {
    try {
      final response = await _supabase
          .from('weekly_pregnancy_info')
          .select()
          .order('week_number', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting all weekly info: $e');
      return [];
    }
  }

  /// Get weekly info by trimester
  Future<List<Map<String, dynamic>>> getWeeklyInfoByTrimester(
      String trimester) async {
    try {
      final response = await _supabase
          .from('weekly_pregnancy_info')
          .select()
          .eq('trimester', trimester)
          .order('week_number', ascending: true);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error getting weekly info by trimester: $e');
      return [];
    }
  }
}
