import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/mood_log.dart';
import '../models/journal_entry.dart';
import '../models/meditation_session.dart';
import '../models/mental_health_models.dart';

class MentalHealthService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  // ===== MOOD LOGS =====

  /// Log today's mood
  Future<MoodLog> logMood({
    required String mood,
    int? moodIntensity,
    String? energyLevel,
    String? sleepQuality,
    int? stressLevel,
    String? notes,
    List<String>? triggers,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final data = {
        'id': _uuid.v4(),
        'user_id': userId,
        'log_date': today.toIso8601String().split('T')[0],
        'mood': mood,
        'mood_intensity': moodIntensity,
        'energy_level': energyLevel,
        'sleep_quality': sleepQuality,
        'stress_level': stressLevel,
        'notes': notes,
        'triggers': triggers,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final response = await _supabase
          .from('mood_logs')
          .upsert(data, onConflict: 'user_id,log_date')
          .select()
          .single();

      return MoodLog.fromJson(response);
    } catch (e) {
      print('Error logging mood: $e');
      rethrow;
    }
  }

  /// Get mood logs for a date range
  Future<List<MoodLog>> getMoodLogs({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var query = _supabase.from('mood_logs').select().eq('user_id', userId);

      if (startDate != null) {
        query =
            query.gte('log_date', startDate.toIso8601String().split('T')[0]);
      }
      if (endDate != null) {
        query = query.lte('log_date', endDate.toIso8601String().split('T')[0]);
      }

      final response = await query.order('log_date', ascending: false);

      return (response as List).map((e) => MoodLog.fromJson(e)).toList();
    } catch (e) {
      print('Error getting mood logs: $e');
      return [];
    }
  }

  /// Get today's mood log
  Future<MoodLog?> getTodayMood() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await _supabase
          .from('mood_logs')
          .select()
          .eq('user_id', userId)
          .eq('log_date', today)
          .maybeSingle();

      if (response == null) return null;
      return MoodLog.fromJson(response);
    } catch (e) {
      print('Error getting today mood: $e');
      return null;
    }
  }

  /// Get mood statistics
  Future<Map<String, dynamic>> getMoodStatistics({int days = 30}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final startDate = DateTime.now().subtract(Duration(days: days));

      final logs = await getMoodLogs(startDate: startDate);

      if (logs.isEmpty) {
        return <String, dynamic>{
          'total_logs': 0,
          'most_common_mood': null,
          'average_stress': 0.0,
          'mood_counts': <String, dynamic>{},
        };
      }

      final moodCounts = <String, int>{};
      var totalStress = 0.0;
      var stressCount = 0;

      for (var log in logs) {
        moodCounts[log.mood] = (moodCounts[log.mood] ?? 0) + 1;
        if (log.stressLevel != null) {
          totalStress += log.stressLevel!;
          stressCount++;
        }
      }

      final mostCommonMood =
          moodCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      return <String, dynamic>{
        'total_logs': logs.length,
        'most_common_mood': mostCommonMood,
        'average_stress': stressCount > 0 ? totalStress / stressCount : 0.0,
        'mood_counts': Map<String, dynamic>.from(moodCounts),
      };
    } catch (e) {
      print('Error getting mood statistics: $e');
      return <String, dynamic>{};
    }
  }

  // ===== JOURNAL ENTRIES =====

  /// Create journal entry
  Future<JournalEntry> createJournalEntry({
    required String content,
    String? title,
    String? mood,
    List<String>? triggers,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();

      final data = {
        'id': _uuid.v4(),
        'user_id': userId,
        'entry_date': now.toIso8601String().split('T')[0],
        'title': title,
        'content': content,
        'mood': mood,
        'triggers': triggers,
        'is_private': true,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final response = await _supabase
          .from('journal_entries')
          .insert(data)
          .select()
          .single();

      return JournalEntry.fromJson(response);
    } catch (e) {
      print('Error creating journal entry: $e');
      rethrow;
    }
  }

  /// Get journal entries
  Future<List<JournalEntry>> getJournalEntries({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var query =
          _supabase.from('journal_entries').select().eq('user_id', userId);

      if (startDate != null) {
        query =
            query.gte('entry_date', startDate.toIso8601String().split('T')[0]);
      }
      if (endDate != null) {
        query =
            query.lte('entry_date', endDate.toIso8601String().split('T')[0]);
      }

      final response = await query.order('entry_date', ascending: false);

      return (response as List).map((e) => JournalEntry.fromJson(e)).toList();
    } catch (e) {
      print('Error getting journal entries: $e');
      return [];
    }
  }

  /// Update journal entry
  Future<void> updateJournalEntry({
    required String entryId,
    String? title,
    String? content,
    String? mood,
    List<String>? triggers,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final data = {
        if (title != null) 'title': title,
        if (content != null) 'content': content,
        if (mood != null) 'mood': mood,
        if (triggers != null) 'triggers': triggers,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase
          .from('journal_entries')
          .update(data)
          .eq('id', entryId)
          .eq('user_id', userId);
    } catch (e) {
      print('Error updating journal entry: $e');
      rethrow;
    }
  }

  /// Delete journal entry
  Future<void> deleteJournalEntry(String entryId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('journal_entries')
          .delete()
          .eq('id', entryId)
          .eq('user_id', userId);
    } catch (e) {
      print('Error deleting journal entry: $e');
      rethrow;
    }
  }

  // ===== MEDITATION SESSIONS =====

  /// Log meditation session
  Future<MeditationSession> logMeditation({
    required String sessionType,
    String? technique,
    required int durationMinutes,
    String? moodBefore,
    String? moodAfter,
    String? notes,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();

      final data = {
        'id': _uuid.v4(),
        'user_id': userId,
        'session_date': now.toIso8601String().split('T')[0],
        'session_type': sessionType,
        'technique': technique,
        'duration_minutes': durationMinutes,
        'mood_before': moodBefore,
        'mood_after': moodAfter,
        'notes': notes,
        'created_at': now.toIso8601String(),
      };

      final response = await _supabase
          .from('meditation_sessions')
          .insert(data)
          .select()
          .single();

      return MeditationSession.fromJson(response);
    } catch (e) {
      print('Error logging meditation: $e');
      rethrow;
    }
  }

  /// Get meditation sessions
  Future<List<MeditationSession>> getMeditationSessions({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var query =
          _supabase.from('meditation_sessions').select().eq('user_id', userId);

      if (startDate != null) {
        query = query.gte(
            'session_date', startDate.toIso8601String().split('T')[0]);
      }
      if (endDate != null) {
        query =
            query.lte('session_date', endDate.toIso8601String().split('T')[0]);
      }

      final response = await query.order('session_date', ascending: false);

      return (response as List)
          .map((e) => MeditationSession.fromJson(e))
          .toList();
    } catch (e) {
      print('Error getting meditation sessions: $e');
      return [];
    }
  }

  /// Get meditation statistics
  Future<Map<String, dynamic>> getMeditationStatistics({int days = 30}) async {
    try {
      final startDate = DateTime.now().subtract(Duration(days: days));
      final sessions = await getMeditationSessions(startDate: startDate);

      if (sessions.isEmpty) {
        return {
          'total_sessions': 0,
          'total_minutes': 0,
          'average_duration': 0,
          'sessions_with_improvement': 0,
        };
      }

      final totalMinutes = sessions.fold<int>(
          0, (sum, session) => sum + session.durationMinutes);

      final sessionsWithImprovement =
          sessions.where((s) => s.hasMoodImprovement).length;

      return {
        'total_sessions': sessions.length,
        'total_minutes': totalMinutes,
        'average_duration': totalMinutes / sessions.length,
        'sessions_with_improvement': sessionsWithImprovement,
      };
    } catch (e) {
      print('Error getting meditation statistics: $e');
      return {};
    }
  }

  // ===== MOOD TRIGGERS =====

  /// Get all mood triggers
  Future<List<MoodTrigger>> getAllTriggers() async {
    try {
      final response =
          await _supabase.from('mood_triggers').select().order('trigger_name');

      return (response as List).map((e) => MoodTrigger.fromJson(e)).toList();
    } catch (e) {
      print('Error getting triggers: $e');
      return [];
    }
  }

  /// Get triggers by category
  Future<List<MoodTrigger>> getTriggersByCategory(String category) async {
    try {
      final response = await _supabase
          .from('mood_triggers')
          .select()
          .eq('category', category)
          .order('trigger_name');

      return (response as List).map((e) => MoodTrigger.fromJson(e)).toList();
    } catch (e) {
      print('Error getting triggers by category: $e');
      return [];
    }
  }

  // ===== MENTAL HEALTH RESOURCES =====

  /// Get all resources
  Future<List<MentalHealthResource>> getAllResources() async {
    try {
      final response = await _supabase
          .from('mental_health_resources')
          .select()
          .order('is_emergency', ascending: false)
          .order('title');

      return (response as List)
          .map((e) => MentalHealthResource.fromJson(e))
          .toList();
    } catch (e) {
      print('Error getting resources: $e');
      return [];
    }
  }

  /// Get resources by category (updated for dynamic resources)
  Future<List<MentalHealthResource>> getResourcesByCategory(
      String category) async {
    try {
      final response = await _supabase
          .from('mental_health_resources')
          .select()
          .eq('is_active', true)
          .eq('category', category)
          .order('sort_order');

      return (response as List)
          .map((e) => MentalHealthResource.fromJson(e))
          .toList();
    } catch (e) {
      print('Error getting resources by category: $e');
      return [];
    }
  }

  /// Get emergency resources
  Future<List<MentalHealthResource>> getEmergencyResources() async {
    try {
      final response = await _supabase
          .from('mental_health_resources')
          .select()
          .eq('is_emergency', true)
          .order('title');

      return (response as List)
          .map((e) => MentalHealthResource.fromJson(e))
          .toList();
    } catch (e) {
      print('Error getting emergency resources: $e');
      return [];
    }
  }

  // ===== ANALYTICS =====

  /// Detect PMS mood pattern
  Future<bool> hasPMSPattern() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return false;

      // Call the database function
      final response = await _supabase
          .rpc('detect_pms_pattern', params: {'p_user_id': userId});

      // If we have data showing mood drops before period consistently
      return (response as List).length >= 3; // At least 3 occurrences
    } catch (e) {
      print('Error detecting PMS pattern: $e');
      return false;
    }
  }

  /// Get mood trend
  Future<List<Map<String, dynamic>>> getMoodTrend({int days = 30}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase
          .rpc('get_mood_trend', params: {'p_user_id': userId, 'p_days': days});

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting mood trend: $e');
      return [];
    }
  }

  // ===== DYNAMIC RESOURCES (DATABASE-DRIVEN) =====

  /// Get all active resources
  Future<List<MentalHealthResource>> getAllActiveResources() async {
    try {
      final response = await _supabase
          .from('mental_health_resources')
          .select()
          .eq('is_active', true)
          .order('sort_order');

      return (response as List)
          .map((e) => MentalHealthResource.fromJson(e))
          .toList();
    } catch (e) {
      print('Error getting all active resources: $e');
      return [];
    }
  }

  /// Get resources by tags
  Future<List<Map<String, dynamic>>> getResourcesByTags(
      List<String> tags) async {
    try {
      final response = await _supabase
          .rpc('get_resources_by_tags', params: {'search_tags': tags});

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting resources by tags: $e');
      return [];
    }
  }

  /// Get personalized resources based on user's mood and profile
  Future<List<Map<String, dynamic>>> getPersonalizedResources(
      {int limit = 10}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _supabase.rpc('get_personalized_resources',
          params: {'p_user_id': userId, 'p_limit': limit});

      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      print('Error getting personalized resources: $e');
      return [];
    }
  }

  /// Get all resource categories
  Future<List<String>> getResourceCategories() async {
    try {
      final response = await _supabase
          .from('mental_health_resources')
          .select('category')
          .eq('is_active', true);

      final categories = (response as List)
          .map((e) => e['category'] as String)
          .toSet()
          .toList();

      categories.sort();
      return categories;
    } catch (e) {
      print('Error getting resource categories: $e');
      return [];
    }
  }
}
