import 'package:flutter/material.dart';
import '../models/pregnancy_profile.dart';
import '../models/prenatal_appointment.dart';
import '../services/pregnancy_tracker_service.dart';
import 'package:intl/intl.dart';

class PrenatalAppointmentsScreen extends StatefulWidget {
  final PregnancyProfile profile;

  const PrenatalAppointmentsScreen({super.key, required this.profile});

  @override
  State<PrenatalAppointmentsScreen> createState() =>
      _PrenatalAppointmentsScreenState();
}

class _PrenatalAppointmentsScreenState
    extends State<PrenatalAppointmentsScreen> {
  final PregnancyTrackerService _service = PregnancyTrackerService();
  List<PrenatalAppointment> _appointments = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    setState(() => _isLoading = true);
    final appointments = await _service.getAllAppointments(widget.profile.id);
    setState(() {
      _appointments = appointments;
      _isLoading = false;
    });
  }

  List<PrenatalAppointment> get _upcomingAppointments =>
      _appointments.where((a) => a.isUpcoming).toList();

  List<PrenatalAppointment> get _pastAppointments =>
      _appointments.where((a) => !a.isUpcoming).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Prenatal Appointments'),
        backgroundColor: const Color(0xFFFFB6C1),
        foregroundColor: Colors.black87,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAppointments,
              child: _appointments.isEmpty
                  ? _buildEmptyState()
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        if (_upcomingAppointments.isNotEmpty) ...[
                          const Text(
                            'Upcoming Appointments',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._upcomingAppointments
                              .map((apt) => _buildAppointmentCard(apt)),
                          const SizedBox(height: 24),
                        ],
                        if (_pastAppointments.isNotEmpty) ...[
                          const Text(
                            'Past Appointments',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._pastAppointments
                              .map((apt) => _buildAppointmentCard(apt)),
                        ],
                      ],
                    ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAppointmentDialog(),
        backgroundColor: const Color(0xFFFFB6C1),
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text('Add Appointment'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB6C1).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.calendar_today,
                size: 64,
                color: Color(0xFFFFB6C1),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Appointments Yet',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Add your first prenatal appointment to get started',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard(PrenatalAppointment appointment) {
    final isPast = appointment.isPast;
    final isCompleted = appointment.completed;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showAppointmentDialog(appointment: appointment),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.green.withOpacity(0.1)
                          : isPast
                              ? Colors.orange.withOpacity(0.1)
                              : const Color(0xFFFFB6C1).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isCompleted ? Icons.check_circle : Icons.calendar_today,
                      color: isCompleted
                          ? Colors.green
                          : isPast
                              ? Colors.orange
                              : const Color(0xFFFFB6C1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.appointmentType,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (appointment.weekNumber != null)
                          Text(
                            'Week ${appointment.weekNumber}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'COMPLETED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  else if (isPast)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'MISSED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.event, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('EEEE, MMMM d, y')
                        .format(appointment.appointmentDate),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    appointment.appointmentTime,
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              if (appointment.doctorName != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Dr. ${appointment.doctorName}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ],
              if (appointment.location != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        appointment.location!,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ],
              if (appointment.testsPlanned != null &&
                  appointment.testsPlanned!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: appointment.testsPlanned!
                      .map((test) => Chip(
                            label: Text(test),
                            backgroundColor:
                                const Color(0xFFFFB6C1).withOpacity(0.2),
                            labelStyle: const TextStyle(fontSize: 12),
                          ))
                      .toList(),
                ),
              ],
              if (!isCompleted && appointment.isUpcoming) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => _deleteAppointment(appointment.id),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('Delete'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => _markAsCompleted(appointment.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text('Mark Complete'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _showAppointmentDialog({PrenatalAppointment? appointment}) {
    final isEdit = appointment != null;
    final typeController =
        TextEditingController(text: appointment?.appointmentType ?? '');
    final doctorController =
        TextEditingController(text: appointment?.doctorName ?? '');
    final locationController =
        TextEditingController(text: appointment?.location ?? '');
    final notesController =
        TextEditingController(text: appointment?.notes ?? '');
    DateTime selectedDate = appointment?.appointmentDate ?? DateTime.now();
    TimeOfDay selectedTime = appointment != null
        ? TimeOfDay.fromDateTime(appointment.appointmentDateTime)
        : TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEdit ? 'Edit Appointment' : 'Add Appointment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: typeController,
                  decoration: const InputDecoration(
                    labelText: 'Appointment Type *',
                    hintText: 'e.g., First Prenatal Visit, Ultrasound',
                    prefixIcon: Icon(Icons.medical_services),
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: const Text('Date'),
                  subtitle: Text(DateFormat('MMMM d, y').format(selectedDate)),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDate = date);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.access_time),
                  title: const Text('Time'),
                  subtitle: Text(selectedTime.format(context)),
                  onTap: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (time != null) {
                      setState(() => selectedTime = time);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: doctorController,
                  decoration: const InputDecoration(
                    labelText: 'Doctor Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    prefixIcon: Icon(Icons.note),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (typeController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Please enter appointment type')),
                  );
                  return;
                }

                final timeString =
                    '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}:00';

                if (isEdit) {
                  await _service.updateAppointment(
                    appointment.id,
                    {
                      'appointment_type': typeController.text,
                      'appointment_date':
                          selectedDate.toIso8601String().split('T')[0],
                      'appointment_time': timeString,
                      'doctor_name': doctorController.text.isEmpty
                          ? null
                          : doctorController.text,
                      'location': locationController.text.isEmpty
                          ? null
                          : locationController.text,
                      'notes': notesController.text.isEmpty
                          ? null
                          : notesController.text,
                      'week_number': widget.profile.currentWeek,
                    },
                  );
                } else {
                  await _service.createAppointment(
                    pregnancyId: widget.profile.id,
                    appointmentType: typeController.text,
                    appointmentDate: selectedDate,
                    appointmentTime: timeString,
                    doctorName: doctorController.text.isEmpty
                        ? null
                        : doctorController.text,
                    location: locationController.text.isEmpty
                        ? null
                        : locationController.text,
                    notes: notesController.text.isEmpty
                        ? null
                        : notesController.text,
                    weekNumber: widget.profile.currentWeek,
                  );
                }

                Navigator.pop(context);
                _loadAppointments();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        isEdit ? 'Appointment updated' : 'Appointment created'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFB6C1),
                foregroundColor: Colors.black87,
              ),
              child: Text(isEdit ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markAsCompleted(String appointmentId) async {
    await _service.completeAppointment(appointmentId);
    _loadAppointments();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Appointment marked as completed'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _deleteAppointment(String appointmentId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Appointment'),
        content:
            const Text('Are you sure you want to delete this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _service.deleteAppointment(appointmentId);
      _loadAppointments();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Appointment deleted'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
