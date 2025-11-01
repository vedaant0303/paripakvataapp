import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/doctor.dart';
import '../models/consultation.dart';
import '../models/doctor_review.dart';
import '../models/prescription.dart';

class DoctorConsultationService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final _uuid = const Uuid();

  // ===== DOCTORS =====

  /// Get all doctors
  Future<List<Doctor>> getAllDoctors() async {
    try {
      final response = await _supabase
          .from('doctors')
          .select()
          .eq('is_available', true)
          .order('rating', ascending: false);

      return (response as List).map((e) => Doctor.fromJson(e)).toList();
    } catch (e) {
      print('Error getting doctors: $e');
      return [];
    }
  }

  /// Get doctors by specialty
  Future<List<Doctor>> getDoctorsBySpecialty(String specialty) async {
    try {
      final response = await _supabase
          .from('doctors')
          .select()
          .eq('specialty', specialty)
          .eq('is_available', true)
          .order('rating', ascending: false);

      return (response as List).map((e) => Doctor.fromJson(e)).toList();
    } catch (e) {
      print('Error getting doctors by specialty: $e');
      return [];
    }
  }

  /// Search doctors by name or specialty
  Future<List<Doctor>> searchDoctors(String query) async {
    try {
      final response = await _supabase
          .from('doctors')
          .select()
          .or('name.ilike.%$query%,specialty.ilike.%$query%')
          .eq('is_available', true)
          .order('rating', ascending: false);

      return (response as List).map((e) => Doctor.fromJson(e)).toList();
    } catch (e) {
      print('Error searching doctors: $e');
      return [];
    }
  }

  /// Get doctor by ID
  Future<Doctor?> getDoctorById(String doctorId) async {
    try {
      final response = await _supabase
          .from('doctors')
          .select()
          .eq('id', doctorId)
          .maybeSingle();

      if (response == null) return null;
      return Doctor.fromJson(response);
    } catch (e) {
      print('Error getting doctor: $e');
      return null;
    }
  }

  /// Get all specialties
  Future<List<String>> getAllSpecialties() async {
    try {
      final response = await _supabase
          .from('doctors')
          .select('specialty')
          .eq('is_available', true);

      final specialties = (response as List)
          .map((e) => e['specialty'] as String)
          .toSet()
          .toList();

      specialties.sort();
      return specialties;
    } catch (e) {
      print('Error getting specialties: $e');
      return [];
    }
  }

  // ===== CONSULTATIONS =====

  /// Book a consultation
  Future<Consultation> bookConsultation({
    required String doctorId,
    required DateTime appointmentDate,
    required String timeSlot,
    required double consultationFee,
    String consultationType = 'video',
    String? patientNotes,
    String? symptoms,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final now = DateTime.now();
      final data = {
        'id': _uuid.v4(),
        'doctor_id': doctorId,
        'patient_id': userId,
        'appointment_date': appointmentDate.toIso8601String().split('T')[0],
        'time_slot': timeSlot,
        'status': 'scheduled',
        'consultation_type': consultationType,
        'consultation_fee': consultationFee,
        'payment_status': 'pending',
        'duration_minutes': 30,
        'patient_notes': patientNotes,
        'symptoms': symptoms,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final response =
          await _supabase.from('consultations').insert(data).select().single();

      return Consultation.fromJson(response);
    } catch (e) {
      print('Error booking consultation: $e');
      rethrow;
    }
  }

  /// Get user's consultations
  Future<List<Consultation>> getMyConsultations({String? status}) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      var query =
          _supabase.from('consultations').select().eq('patient_id', userId);

      if (status != null) {
        query = query.eq('status', status);
      }

      final response = await query
          .order('appointment_date', ascending: false)
          .order('time_slot', ascending: false);

      return (response as List).map((e) => Consultation.fromJson(e)).toList();
    } catch (e) {
      print('Error getting consultations: $e');
      return [];
    }
  }

  /// Get upcoming consultations
  Future<List<Consultation>> getUpcomingConsultations() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final today = DateTime.now().toIso8601String().split('T')[0];

      final response = await _supabase
          .from('consultations')
          .select()
          .eq('patient_id', userId)
          .eq('status', 'scheduled')
          .gte('appointment_date', today)
          .order('appointment_date', ascending: true)
          .order('time_slot', ascending: true);

      return (response as List).map((e) => Consultation.fromJson(e)).toList();
    } catch (e) {
      print('Error getting upcoming consultations: $e');
      return [];
    }
  }

  /// Cancel consultation
  Future<void> cancelConsultation(String consultationId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('consultations')
          .update({
            'status': 'cancelled',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', consultationId)
          .eq('patient_id', userId);
    } catch (e) {
      print('Error cancelling consultation: $e');
      rethrow;
    }
  }

  /// Update payment status
  Future<void> updatePaymentStatus({
    required String consultationId,
    required String paymentStatus,
    String? paymentId,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      await _supabase
          .from('consultations')
          .update({
            'payment_status': paymentStatus,
            'payment_id': paymentId,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', consultationId)
          .eq('patient_id', userId);
    } catch (e) {
      print('Error updating payment status: $e');
      rethrow;
    }
  }

  /// Join consultation (get meeting link)
  Future<String?> joinConsultation(String consultationId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('consultations')
          .select('meeting_link, status')
          .eq('id', consultationId)
          .eq('patient_id', userId)
          .single();

      if (response['status'] != 'scheduled' &&
          response['status'] != 'in_progress') {
        throw Exception('Consultation is not active');
      }

      // If no meeting link exists, generate one (placeholder for now)
      String? meetingLink = response['meeting_link'] as String?;
      if (meetingLink == null || meetingLink.isEmpty) {
        // In production, this would integrate with Agora/Jitsi to create a room
        meetingLink =
            'https://meet.paripakvata.com/consultation-$consultationId';

        await _supabase
            .from('consultations')
            .update({
              'meeting_link': meetingLink,
              'status': 'in_progress',
              'started_at': DateTime.now().toIso8601String(),
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', consultationId)
            .eq('patient_id', userId);
      }

      return meetingLink;
    } catch (e) {
      print('Error joining consultation: $e');
      rethrow;
    }
  }

  // ===== REVIEWS =====

  /// Get doctor reviews
  Future<List<DoctorReview>> getDoctorReviews(String doctorId) async {
    try {
      final response = await _supabase
          .from('doctor_reviews')
          .select()
          .eq('doctor_id', doctorId)
          .order('created_at', ascending: false);

      return (response as List).map((e) => DoctorReview.fromJson(e)).toList();
    } catch (e) {
      print('Error getting reviews: $e');
      return [];
    }
  }

  /// Add review
  Future<DoctorReview> addReview({
    required String doctorId,
    required String consultationId,
    required int rating,
    String? comment,
  }) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      // Check if user already reviewed this consultation
      final existing = await _supabase
          .from('doctor_reviews')
          .select()
          .eq('consultation_id', consultationId)
          .eq('patient_id', userId)
          .maybeSingle();

      if (existing != null) {
        throw Exception('You have already reviewed this consultation');
      }

      final data = {
        'id': _uuid.v4(),
        'doctor_id': doctorId,
        'patient_id': userId,
        'consultation_id': consultationId,
        'rating': rating,
        'comment': comment,
        'is_verified': true, // Verified because they had a consultation
        'created_at': DateTime.now().toIso8601String(),
      };

      final response =
          await _supabase.from('doctor_reviews').insert(data).select().single();

      return DoctorReview.fromJson(response);
    } catch (e) {
      print('Error adding review: $e');
      rethrow;
    }
  }

  // ===== PRESCRIPTIONS =====

  /// Get prescriptions for a consultation
  Future<Prescription?> getPrescription(String consultationId) async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('prescriptions')
          .select()
          .eq('consultation_id', consultationId)
          .eq('patient_id', userId)
          .maybeSingle();

      if (response == null) return null;
      return Prescription.fromJson(response);
    } catch (e) {
      print('Error getting prescription: $e');
      return null;
    }
  }

  /// Get all user's prescriptions
  Future<List<Prescription>> getMyPrescriptions() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('User not authenticated');

      final response = await _supabase
          .from('prescriptions')
          .select()
          .eq('patient_id', userId)
          .order('created_at', ascending: false);

      return (response as List).map((e) => Prescription.fromJson(e)).toList();
    } catch (e) {
      print('Error getting prescriptions: $e');
      return [];
    }
  }

  // ===== AVAILABLE TIME SLOTS =====

  /// Get available time slots for a doctor on a specific date
  Future<List<String>> getAvailableTimeSlots({
    required String doctorId,
    required DateTime date,
  }) async {
    try {
      // Skip past dates
      final today = DateTime.now();
      if (date.isBefore(DateTime(today.year, today.month, today.day))) {
        return [];
      }

      // Get doctor's time slots for the day of week
      final dayOfWeek = date.weekday % 7; // Convert to 0=Sunday format

      final slotsResponse = await _supabase
          .from('doctor_time_slots')
          .select()
          .eq('doctor_id', doctorId)
          .eq('day_of_week', dayOfWeek)
          .eq('is_available', true)
          .maybeSingle();

      // If no time slots in database, generate default slots (9 AM - 5 PM, weekdays only)
      String startTime;
      String endTime;
      int slotDuration;

      if (slotsResponse == null) {
        // Check if it's a weekday (Monday-Friday)
        if (dayOfWeek == 0 || dayOfWeek == 6) {
          // Sunday or Saturday - limited hours
          if (dayOfWeek == 6) {
            startTime = '09:00';
            endTime = '13:00'; // Saturday half day
            slotDuration = 30;
          } else {
            return []; // No Sunday slots
          }
        } else {
          // Weekday - full day
          startTime = '09:00';
          endTime = '17:00';
          slotDuration = 30;
        }
      } else {
        startTime = slotsResponse['start_time'] as String;
        endTime = slotsResponse['end_time'] as String;
        slotDuration = slotsResponse['slot_duration'] as int;
      }

      // Get already booked consultations for this date
      final bookedResponse = await _supabase
          .from('consultations')
          .select('time_slot')
          .eq('doctor_id', doctorId)
          .eq('appointment_date', date.toIso8601String().split('T')[0])
          .inFilter('status', ['scheduled', 'in_progress']);

      final bookedSlots =
          (bookedResponse as List).map((e) => e['time_slot'] as String).toSet();

      // Generate time slots
      final slots = _generateTimeSlots(startTime, endTime, slotDuration);

      // Filter out booked slots and past slots for today
      final now = DateTime.now();
      final isToday = date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;

      return slots.where((slot) {
        if (bookedSlots.contains(slot)) return false;

        // If it's today, filter out past time slots
        if (isToday) {
          final slotTime = _parseTimeSlot(slot);
          final slotDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            slotTime.$1,
            slotTime.$2,
          );
          return slotDateTime.isAfter(now.add(const Duration(hours: 1)));
        }

        return true;
      }).toList();
    } catch (e) {
      print('Error getting available time slots: $e');
      // Return default slots on error for weekdays
      final dayOfWeek = date.weekday % 7;
      if (dayOfWeek != 0 && dayOfWeek != 6) {
        return _generateTimeSlots('09:00', '17:00', 30);
      }
      return [];
    }
  }

  (int, int) _parseTimeSlot(String timeSlot) {
    final parts = timeSlot.split(':');
    return (int.parse(parts[0]), int.parse(parts[1]));
  }

  List<String> _generateTimeSlots(String start, String end, int duration) {
    final slots = <String>[];

    final startParts = start.split(':');
    final endParts = end.split(':');

    int startMinutes = int.parse(startParts[0]) * 60 + int.parse(startParts[1]);
    final endMinutes = int.parse(endParts[0]) * 60 + int.parse(endParts[1]);

    while (startMinutes < endMinutes) {
      final hours = startMinutes ~/ 60;
      final minutes = startMinutes % 60;
      slots.add(
          '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}');
      startMinutes += duration;
    }

    return slots;
  }
}
