import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/mental_health_service.dart';
import '../models/mood_log.dart';

class MoodTrendsScreen extends StatefulWidget {
  const MoodTrendsScreen({super.key});

  @override
  State<MoodTrendsScreen> createState() => _MoodTrendsScreenState();
}

class _MoodTrendsScreenState extends State<MoodTrendsScreen> {
  final _service = MentalHealthService();
  List<MoodLog> _moodLogs = [];
  Map<String, dynamic>? _statistics;
  bool _hasPMSPattern = false;
  bool _isLoading = true;
  int _selectedDays = 30;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final endDate = DateTime.now();
    final startDate = endDate.subtract(Duration(days: _selectedDays));

    final logs =
        await _service.getMoodLogs(startDate: startDate, endDate: endDate);
    final stats = await _service.getMoodStatistics(days: _selectedDays);
    final pmsPattern = await _service.hasPMSPattern();

    setState(() {
      _moodLogs = logs;
      _statistics = stats;
      _hasPMSPattern = pmsPattern;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: AppBar(
        title: const Text(
          '📊 Mood Trends',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF87CEEB),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF87CEEB),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time Period Selector
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        _PeriodChip(
                          label: '7 Days',
                          isSelected: _selectedDays == 7,
                          onTap: () {
                            setState(() => _selectedDays = 7);
                            _loadData();
                          },
                        ),
                        _PeriodChip(
                          label: '30 Days',
                          isSelected: _selectedDays == 30,
                          onTap: () {
                            setState(() => _selectedDays = 30);
                            _loadData();
                          },
                        ),
                        _PeriodChip(
                          label: '90 Days',
                          isSelected: _selectedDays == 90,
                          onTap: () {
                            setState(() => _selectedDays = 90);
                            _loadData();
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Statistics Cards
                  if (_statistics != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.auto_graph,
                            label: 'Total Logs',
                            value: '${_statistics!['total_logs']}',
                            color: const Color(0xFF87CEEB),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.sentiment_satisfied_rounded,
                            label: 'Most Common',
                            value: _statistics!['most_common_mood'] ?? 'N/A',
                            color: const Color(0xFFFFB6C1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.psychology_rounded,
                            label: 'Avg Stress',
                            value: _statistics!['average_stress_level'] != null
                                ? '${_statistics!['average_stress_level'].toStringAsFixed(1)}/10'
                                : 'N/A',
                            color: const Color(0xFFFFCC99),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.timeline,
                            label: 'Days Tracked',
                            value: '$_selectedDays',
                            color: const Color(0xFFA8E6CF),
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 24),

                  // PMS Pattern Detection
                  if (_hasPMSPattern)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFB8A4F5), Color(0xFF9B7EDE)],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Text('🩸', style: TextStyle(fontSize: 40)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'PMS Pattern Detected',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Your mood tends to shift 3-7 days before your period',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Mood Timeline
                  const Text(
                    'Mood Timeline',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF4682B4),
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_moodLogs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.show_chart,
                              size: 60,
                              color: Color(0xFF87CEEB),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No mood data for this period',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._moodLogs.reversed
                        .map((log) => _MoodTimelineCard(log: log)),

                  const SizedBox(height: 24),

                  // Mood Distribution
                  if (_statistics != null &&
                      _statistics!['mood_counts'] != null) ...[
                    const Text(
                      'Mood Distribution',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4682B4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: (_statistics!['mood_counts']
                                as Map<String, dynamic>)
                            .entries
                            .map((entry) => _MoodDistributionBar(
                                  mood: entry.key,
                                  count: entry.value as int,
                                  total: _statistics!['total_logs'] as int,
                                ))
                            .toList(),
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PeriodChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF87CEEB) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _MoodTimelineCard extends StatelessWidget {
  final MoodLog log;

  const _MoodTimelineCard({required this.log});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              Color(int.parse('0xFF${log.moodColorHex.replaceAll('#', '')}')),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Text(
            log.moodEmoji,
            style: const TextStyle(fontSize: 40),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.moodDisplay,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4682B4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, MMM dd').format(log.logDate),
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
                if (log.notes != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    log.notes!,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      fontStyle: FontStyle.italic,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Column(
            children: [
              _MiniStat(
                icon: Icons.favorite,
                value: '${log.moodIntensity}',
                color: const Color(0xFFFF69B4),
              ),
              const SizedBox(height: 8),
              _MiniStat(
                icon: Icons.psychology,
                value: '${log.stressLevel}',
                color: const Color(0xFFFFCC99),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value;
  final Color color;

  const _MiniStat({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoodDistributionBar extends StatelessWidget {
  final String mood;
  final int count;
  final int total;

  const _MoodDistributionBar({
    required this.mood,
    required this.count,
    required this.total,
  });

  String _getMoodEmoji(String mood) {
    const moodEmojis = {
      'happy': '😊',
      'sad': '😔',
      'anxious': '😰',
      'stressed': '😤',
      'calm': '😌',
      'angry': '😠',
      'depressed': '😢',
      'excited': '🤗',
      'overwhelmed': '😵',
    };
    return moodEmojis[mood] ?? '😐';
  }

  @override
  Widget build(BuildContext context) {
    final percentage = (count / total * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _getMoodEmoji(mood),
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mood[0].toUpperCase() + mood.substring(1),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$count ($percentage%)',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: count / total,
              backgroundColor: const Color(0xFFFFE4E1),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF87CEEB),
              ),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
}
