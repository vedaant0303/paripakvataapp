import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/consultation.dart';
import '../services/doctor_consultation_service.dart';
import 'review_doctor_screen.dart';

class ConsultationHistoryScreen extends StatefulWidget {
  const ConsultationHistoryScreen({super.key});

  @override
  State<ConsultationHistoryScreen> createState() =>
      _ConsultationHistoryScreenState();
}

class _ConsultationHistoryScreenState extends State<ConsultationHistoryScreen>
    with SingleTickerProviderStateMixin {
  final _service = DoctorConsultationService();
  late TabController _tabController;

  List<Consultation> _upcomingConsultations = [];
  List<Consultation> _completedConsultations = [];
  List<Consultation> _cancelledConsultations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadConsultations();
  }

  Future<void> _loadConsultations() async {
    setState(() => _isLoading = true);

    final all = await _service.getMyConsultations();

    setState(() {
      _upcomingConsultations = all
          .where((c) => c.status == 'scheduled' || c.status == 'in_progress')
          .toList();

      _completedConsultations =
          all.where((c) => c.status == 'completed').toList();

      _cancelledConsultations = all
          .where((c) => c.status == 'cancelled' || c.status == 'no_show')
          .toList();

      _isLoading = false;
    });
  }

  Future<void> _cancelConsultation(Consultation consultation) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Consultation'),
        content:
            const Text('Are you sure you want to cancel this consultation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _service.cancelConsultation(consultation.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Consultation cancelled'),
              backgroundColor: Colors.orange,
            ),
          );
          _loadConsultations();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _joinConsultation(Consultation consultation) async {
    try {
      final meetingLink = await _service.joinConsultation(consultation.id);

      if (mounted && meetingLink != null) {
        // In Phase 2, this would open the actual video call screen
        // For now, show a dialog with the meeting link
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('📹 Join Consultation'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                    'Video calling will be available in the next update.'),
                const SizedBox(height: 16),
                const Text('Meeting Link:'),
                const SizedBox(height: 8),
                SelectableText(
                  meetingLink,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFFF69B4),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: AppBar(
        title: const Text(
          '📋 My Consultations',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFF69B4),
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF69B4),
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _buildConsultationList(_upcomingConsultations, 'upcoming'),
                _buildConsultationList(_completedConsultations, 'completed'),
                _buildConsultationList(_cancelledConsultations, 'cancelled'),
              ],
            ),
    );
  }

  Widget _buildConsultationList(List<Consultation> consultations, String type) {
    if (consultations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              type == 'upcoming'
                  ? Icons.calendar_today
                  : type == 'completed'
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
              size: 80,
              color: const Color(0xFFFFB6C1),
            ),
            const SizedBox(height: 16),
            Text(
              type == 'upcoming'
                  ? 'No upcoming consultations'
                  : type == 'completed'
                      ? 'No completed consultations'
                      : 'No cancelled consultations',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadConsultations,
      color: const Color(0xFFFF69B4),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: consultations.length,
        itemBuilder: (context, index) {
          final consultation = consultations[index];
          return _ConsultationCard(
            consultation: consultation,
            type: type,
            onCancel: () => _cancelConsultation(consultation),
            onJoin: () => _joinConsultation(consultation),
            onReview: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReviewDoctorScreen(
                    consultation: consultation,
                  ),
                ),
              );
              if (result == true) {
                _loadConsultations();
              }
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

class _ConsultationCard extends StatelessWidget {
  final Consultation consultation;
  final String type;
  final VoidCallback onCancel;
  final VoidCallback onJoin;
  final VoidCallback onReview;

  const _ConsultationCard({
    required this.consultation,
    required this.type,
    required this.onCancel,
    required this.onJoin,
    required this.onReview,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                        _getStatusColor(consultation.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getStatusColor(consultation.status),
                    ),
                  ),
                  child: Text(
                    consultation.statusDisplay,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(consultation.status),
                    ),
                  ),
                ),
                const Spacer(),
                Icon(
                  _getTypeIcon(consultation.consultationType),
                  color: const Color(0xFFFF69B4),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  consultation.typeDisplay,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFFF69B4),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 12),

            // Date & Time
            Row(
              children: [
                const Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: Color(0xFFFF69B4),
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormat('MMM dd, yyyy')
                      .format(consultation.appointmentDate),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.access_time,
                  size: 16,
                  color: Color(0xFFFF69B4),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatTime(consultation.timeSlot),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Fee
            Row(
              children: [
                const Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Color(0xFFFF69B4),
                ),
                const SizedBox(width: 8),
                Text(
                  '₹${consultation.consultationFee.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFD4547C),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: consultation.isPaid
                        ? const Color(0xFFE8F5E9)
                        : const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    consultation.paymentStatus.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: consultation.isPaid
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFFA726),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Action Buttons
            if (type == 'upcoming')
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: onCancel,
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Cancel'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: consultation.canJoin ? onJoin : null,
                      icon: const Icon(Icons.video_call, size: 18),
                      label: const Text('Join Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF69B4),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            else if (type == 'completed')
              ElevatedButton.icon(
                onPressed: onReview,
                icon: const Icon(Icons.star, size: 18),
                label: const Text('Rate Doctor'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF69B4),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'scheduled':
        return const Color(0xFF2196F3);
      case 'in_progress':
        return const Color(0xFF4CAF50);
      case 'completed':
        return const Color(0xFF9C27B0);
      case 'cancelled':
      case 'no_show':
        return const Color(0xFFF44336);
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'video':
        return Icons.video_call;
      case 'audio':
        return Icons.call;
      case 'chat':
        return Icons.chat;
      default:
        return Icons.help_outline;
    }
  }

  String _formatTime(String timeSlot) {
    final parts = timeSlot.split(':');
    final hour = int.parse(parts[0]);
    final minute = parts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }
}
