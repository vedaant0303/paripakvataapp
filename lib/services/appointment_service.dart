import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../models/appointment.dart';

class AppointmentService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static final AppointmentService _instance = AppointmentService._internal();
  factory AppointmentService() => _instance;

  AppointmentService._internal();

  // Initialize notifications
  Future<void> initialize() async {
    // Initialize timezone
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final androidPlugin =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }

    final iosPlugin =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();

    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - could navigate to appointment details
    print('Notification tapped: ${response.payload}');
  }

  // Create appointment
  Future<Appointment> createAppointment(Appointment appointment) async {
    final userId = _supabase.auth.currentUser!.id;
    final appointmentData = appointment.copyWith(userId: userId).toJson();

    final response = await _supabase
        .from('appointments')
        .insert(appointmentData)
        .select()
        .single();

    final createdAppointment = Appointment.fromJson(response);

    // Schedule notification if reminder is enabled
    if (createdAppointment.reminderEnabled) {
      await _scheduleNotification(createdAppointment);
    }

    return createdAppointment;
  }

  // Get all appointments for current user
  Future<List<Appointment>> getAppointments() async {
    final userId = _supabase.auth.currentUser!.id;

    final response = await _supabase
        .from('appointments')
        .select()
        .eq('user_id', userId)
        .order('appointment_date', ascending: true);

    return (response as List)
        .map((json) => Appointment.fromJson(json))
        .toList();
  }

  // Get upcoming appointments
  Future<List<Appointment>> getUpcomingAppointments() async {
    final userId = _supabase.auth.currentUser!.id;
    final now = DateTime.now();

    final response = await _supabase
        .from('appointments')
        .select()
        .eq('user_id', userId)
        .gte('appointment_date', now.toIso8601String())
        .order('appointment_date', ascending: true);

    return (response as List)
        .map((json) => Appointment.fromJson(json))
        .toList();
  }

  // Update appointment
  Future<Appointment> updateAppointment(Appointment appointment) async {
    final response = await _supabase
        .from('appointments')
        .update(appointment.toJson())
        .eq('id', appointment.id!)
        .select()
        .single();

    final updatedAppointment = Appointment.fromJson(response);

    // Cancel old notification
    await _cancelNotification(appointment.id!);

    // Schedule new notification if reminder is enabled
    if (updatedAppointment.reminderEnabled) {
      await _scheduleNotification(updatedAppointment);
    }

    return updatedAppointment;
  }

  // Delete appointment
  Future<void> deleteAppointment(int appointmentId) async {
    await _cancelNotification(appointmentId);
    await _supabase.from('appointments').delete().eq('id', appointmentId);
  }

  // Schedule notification
  Future<void> _scheduleNotification(Appointment appointment) async {
    if (appointment.id == null) return;

    try {
      // Parse the appointment time
      final timeParts = appointment.appointmentTime.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1].split(' ')[0]);
      final isPM = appointment.appointmentTime.toLowerCase().contains('pm');

      // Create appointment datetime
      var appointmentDateTime = DateTime(
        appointment.appointmentDate.year,
        appointment.appointmentDate.month,
        appointment.appointmentDate.day,
        isPM && hour != 12 ? hour + 12 : (hour == 12 && !isPM ? 0 : hour),
        minute,
      );

      // Schedule notification 30 minutes before
      final notificationTime =
          appointmentDateTime.subtract(const Duration(minutes: 30));

      // Only schedule if notification time is in the future
      if (notificationTime.isAfter(DateTime.now())) {
        final scheduledDate = tz.TZDateTime.from(
          notificationTime,
          tz.local,
        );

        const androidDetails = AndroidNotificationDetails(
          'appointment_channel',
          'Appointment Reminders',
          channelDescription: 'Notifications for upcoming appointments',
          importance: Importance.high,
          priority: Priority.high,
          showWhen: true,
        );

        const iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        const notificationDetails = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        await _notificationsPlugin.zonedSchedule(
          appointment.id!,
          'Upcoming Appointment',
          'Your appointment with Dr. ${appointment.doctorName} is in 30 minutes',
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: appointment.id.toString(),
        );
      }

      // Schedule notification at appointment time
      if (appointmentDateTime.isAfter(DateTime.now())) {
        final scheduledDate = tz.TZDateTime.from(
          appointmentDateTime,
          tz.local,
        );

        const androidDetails = AndroidNotificationDetails(
          'appointment_channel',
          'Appointment Reminders',
          channelDescription: 'Notifications for appointments',
          importance: Importance.max,
          priority: Priority.max,
          showWhen: true,
        );

        const iosDetails = DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        const notificationDetails = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        await _notificationsPlugin.zonedSchedule(
          appointment.id! + 100000, // Different ID for exact time notification
          'Appointment Now!',
          'Your appointment with Dr. ${appointment.doctorName} is now',
          scheduledDate,
          notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          payload: appointment.id.toString(),
        );
      }
    } catch (e) {
      print('Error scheduling notification: $e');
    }
  }

  // Cancel notification
  Future<void> _cancelNotification(int appointmentId) async {
    await _notificationsPlugin.cancel(appointmentId);
    await _notificationsPlugin.cancel(appointmentId + 100000);
  }

  // Show immediate notification (for testing)
  Future<void> showImmediateNotification(Appointment appointment) async {
    const androidDetails = AndroidNotificationDetails(
      'appointment_channel',
      'Appointment Reminders',
      channelDescription: 'Notifications for appointments',
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      appointment.id ?? 0,
      'Appointment Reminder',
      'Appointment with Dr. ${appointment.doctorName}',
      notificationDetails,
      payload: appointment.id.toString(),
    );
  }
}
