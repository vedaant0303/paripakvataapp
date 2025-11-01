import 'package:flutter/material.dart';
import '../models/pregnancy_profile.dart';
import '../models/weekly_development_info.dart';
import '../services/pregnancy_tracker_service.dart';
import 'pregnancy_week_info_screen.dart';
import 'contraction_timer_screen.dart';
import 'kick_counter_screen.dart';
import 'weight_tracker_screen.dart';
import 'prenatal_appointments_screen.dart';

class PregnancyTrackerScreen extends StatefulWidget {
  const PregnancyTrackerScreen({super.key});

  @override
  State<PregnancyTrackerScreen> createState() => _PregnancyTrackerScreenState();
}

class _PregnancyTrackerScreenState extends State<PregnancyTrackerScreen> {
  final PregnancyTrackerService _service = PregnancyTrackerService();
  PregnancyProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final profile = await _service.getActiveProfile();
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pregnancy Tracker'),
        backgroundColor: const Color(0xFFFF6B9D),
        foregroundColor: Colors.white,
        actions: [
          if (_profile != null)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showProfileInfo(),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _profile == null
              ? _buildNoProfileView()
              : _buildDashboard(),
      floatingActionButton: _profile == null
          ? FloatingActionButton.extended(
              onPressed: () => _showCreateProfileDialog(),
              backgroundColor: const Color(0xFFFF6B9D),
              icon: const Icon(Icons.add),
              label: const Text('Start Pregnancy Tracking'),
            )
          : null,
    );
  }

  Widget _buildNoProfileView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B9D).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.pregnant_woman,
                size: 100,
                color: Color(0xFFFF6B9D),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Welcome to Pregnancy Tracker',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Track your pregnancy journey week by week',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            const Text(
              '• Week-by-week baby development\n'
              '• Weight & health tracking\n'
              '• Contraction timer\n'
              '• Kick counter\n'
              '• Prenatal appointment reminders',
              style: TextStyle(fontSize: 16, height: 1.8),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    final weekInfo =
        WeeklyDevelopmentInfo.getInfoForWeek(_profile!.currentWeek);

    return RefreshIndicator(
      onRefresh: _loadProfile,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Progress Card
            _buildProgressCard(),
            const SizedBox(height: 20),

            // Current Week Info
            _buildCurrentWeekCard(weekInfo),
            const SizedBox(height: 20),

            // Quick Actions Grid
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _buildActionCard(
                  'Week Info',
                  Icons.baby_changing_station,
                  const Color(0xFFFF6B9D),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PregnancyWeekInfoScreen(profile: _profile!),
                    ),
                  ),
                ),
                _buildActionCard(
                  'Kick Counter',
                  Icons.favorite,
                  const Color(0xFFE91E63),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          KickCounterScreen(profile: _profile!),
                    ),
                  ),
                ),
                _buildActionCard(
                  'Contractions',
                  Icons.timer,
                  const Color(0xFFFF4081),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ContractionTimerScreen(profile: _profile!),
                    ),
                  ),
                ),
                _buildActionCard(
                  'Weight Tracker',
                  Icons.monitor_weight,
                  const Color(0xFFFFC0CB),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          WeightTrackerScreen(profile: _profile!),
                    ),
                  ),
                ),
                _buildActionCard(
                  'Appointments',
                  Icons.calendar_today,
                  const Color(0xFFFFB6C1),
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PrenatalAppointmentsScreen(profile: _profile!),
                    ),
                  ),
                ),
                _buildActionCard(
                  'Complete',
                  Icons.child_care,
                  Colors.grey,
                  () => _showCompletePregnancyDialog(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard() {
    final daysRemaining = _profile!.daysUntilDue;
    final weeksRemaining = (daysRemaining / 7).floor();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B9D), Color(0xFFFF8FB1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B9D).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Week ${_profile!.currentWeek}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Trimester ${_profile!.currentTrimester}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.pregnant_woman,
                  size: 48,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: _profile!.progressPercentage / 100,
            backgroundColor: Colors.white30,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            minHeight: 8,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  '${_profile!.progressPercentage.toStringAsFixed(1)}% Complete',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  daysRemaining >= 0
                      ? '$weeksRemaining wks, $daysRemaining days left'
                      : '${daysRemaining.abs()} days overdue',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentWeekCard(WeeklyDevelopmentInfo weekInfo) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info, color: Color(0xFFFF6B9D)),
                const SizedBox(width: 8),
                const Text(
                  'This Week',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInfoRow('Baby size', weekInfo.babySize),
            _buildInfoRow('Length', weekInfo.babyLength),
            _buildInfoRow('Weight', weekInfo.babyWeight),
            const SizedBox(height: 12),
            Text(
              weekInfo.fetalDevelopment,
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PregnancyWeekInfoScreen(profile: _profile!),
                  ),
                ),
                icon: const Icon(Icons.arrow_forward),
                label: const Text('View Details'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600])),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreateProfileDialog() {
    final dueDateController = TextEditingController();
    final lmpController = TextEditingController();
    final weightController = TextEditingController();
    final bmiController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start Pregnancy Tracking'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: lmpController,
                decoration: const InputDecoration(
                  labelText: 'Last Menstrual Period',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.now().subtract(const Duration(days: 28)),
                    firstDate:
                        DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    lmpController.text = date.toIso8601String().split('T')[0];
                    // Auto-calculate due date (280 days from LMP)
                    final dueDate = date.add(const Duration(days: 280));
                    dueDateController.text =
                        dueDate.toIso8601String().split('T')[0];
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: dueDateController,
                decoration: const InputDecoration(
                  labelText: 'Due Date',
                  hintText: 'YYYY-MM-DD',
                  prefixIcon: Icon(Icons.baby_changing_station),
                ),
                readOnly: true,
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 280)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    dueDateController.text =
                        date.toIso8601String().split('T')[0];
                  }
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: weightController,
                decoration: const InputDecoration(
                  labelText: 'Pre-Pregnancy Weight (kg)',
                  prefixIcon: Icon(Icons.monitor_weight),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: bmiController,
                decoration: const InputDecoration(
                  labelText: 'Pre-Pregnancy BMI (optional)',
                  prefixIcon: Icon(Icons.fitness_center),
                ),
                keyboardType: TextInputType.number,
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
              if (lmpController.text.isEmpty ||
                  dueDateController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill required fields')),
                );
                return;
              }

              final profile = await _service.createProfile(
                dueDate: DateTime.parse(dueDateController.text),
                lastMenstrualPeriod: DateTime.parse(lmpController.text),
                prePregnancyWeight: weightController.text.isNotEmpty
                    ? double.tryParse(weightController.text)
                    : null,
                prePregnancyBmi: bmiController.text.isNotEmpty
                    ? double.tryParse(bmiController.text)
                    : null,
              );

              Navigator.pop(context);

              if (profile != null) {
                _loadProfile();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pregnancy tracking started!'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6B9D),
            ),
            child: const Text('Start Tracking'),
          ),
        ],
      ),
    );
  }

  void _showProfileInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pregnancy Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(
                'Due Date', _profile!.dueDate.toIso8601String().split('T')[0]),
            _buildInfoRow('LMP',
                _profile!.lastMenstrualPeriod.toIso8601String().split('T')[0]),
            if (_profile!.prePregnancyWeight != null)
              _buildInfoRow(
                  'Pre-Pregnancy Weight', '${_profile!.prePregnancyWeight} kg'),
            if (_profile!.prePregnancyBmi != null)
              _buildInfoRow('Pre-Pregnancy BMI',
                  _profile!.prePregnancyBmi!.toStringAsFixed(1)),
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

  void _showCompletePregnancyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete Pregnancy'),
        content: const Text(
          'Congratulations! 🎉\n\n'
          'Mark your pregnancy as complete? This will archive your tracking data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _service.completePregnancy(_profile!.id);
              Navigator.pop(context);
              _loadProfile();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Pregnancy completed! Congratulations on your new baby!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Complete'),
          ),
        ],
      ),
    );
  }
}
