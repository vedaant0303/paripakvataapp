import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/mental_health_service.dart';
import '../models/meditation_session.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  final _service = MentalHealthService();
  List<MeditationSession> _sessions = [];
  Map<String, dynamic>? _statistics;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final startDate = DateTime.now().subtract(const Duration(days: 30));
    final sessions = await _service.getMeditationSessions(startDate: startDate);
    final stats = await _service.getMeditationStatistics();

    setState(() {
      _sessions = sessions;
      _statistics = stats;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: AppBar(
        title: const Text(
          '🧘 Meditation & Breathing',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFA8E6CF),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFA8E6CF),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Statistics Cards
                  if (_statistics != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.self_improvement,
                            label: 'Total Sessions',
                            value: '${_statistics!['total_sessions']}',
                            color: const Color(0xFFA8E6CF),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.timer,
                            label: 'Total Minutes',
                            value: '${_statistics!['total_minutes']}',
                            color: const Color(0xFF7BC77E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.trending_up,
                            label: 'Avg Duration',
                            value: _statistics!['average_duration'] != null
                                ? '${_statistics!['average_duration'].toStringAsFixed(0)} min'
                                : '0 min',
                            color: const Color(0xFFFFCC99),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.psychology_alt,
                            label: 'Improved',
                            value:
                                '${_statistics!['sessions_with_improvement']}',
                            color: const Color(0xFFB8A4F5),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Breathing Techniques
                  const Text(
                    'Breathing Techniques',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7BC77E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _TechniqueCard(
                    title: '4-7-8 Breathing',
                    emoji: '🌬️',
                    description:
                        'Inhale for 4 counts, hold for 7, exhale for 8',
                    benefits: 'Reduces anxiety, helps sleep',
                    color: const Color(0xFFA8E6CF),
                    onStart: () => _startSession('4-7-8 breathing', 5),
                  ),

                  _TechniqueCard(
                    title: 'Box Breathing',
                    emoji: '📦',
                    description: 'Inhale 4, hold 4, exhale 4, hold 4',
                    benefits: 'Calms nervous system, improves focus',
                    color: const Color(0xFF7BC77E),
                    onStart: () => _startSession('box breathing', 5),
                  ),

                  _TechniqueCard(
                    title: 'Deep Belly Breathing',
                    emoji: '🫁',
                    description: 'Slow, deep breaths from diaphragm',
                    benefits: 'Lowers stress, increases oxygen',
                    color: const Color(0xFFFFCC99),
                    onStart: () => _startSession('deep breathing', 10),
                  ),

                  const SizedBox(height: 24),

                  // Meditation Sessions
                  const Text(
                    'Guided Meditation',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7BC77E),
                    ),
                  ),
                  const SizedBox(height: 16),

                  _MeditationCard(
                    title: 'Body Scan',
                    emoji: '🧘‍♀️',
                    duration: '15 min',
                    description: 'Progressive muscle relaxation',
                    color: const Color(0xFFB8A4F5),
                    onStart: () => _startSession('body scan', 15),
                  ),

                  _MeditationCard(
                    title: 'Mindfulness',
                    emoji: '🌸',
                    duration: '10 min',
                    description: 'Present moment awareness',
                    color: const Color(0xFFFFB6C1),
                    onStart: () => _startSession('mindfulness', 10),
                  ),

                  _MeditationCard(
                    title: 'Loving Kindness',
                    emoji: '💖',
                    duration: '12 min',
                    description: 'Cultivate compassion and warmth',
                    color: const Color(0xFFFFCC99),
                    onStart: () => _startSession('loving kindness', 12),
                  ),

                  const SizedBox(height: 24),

                  // Recent Sessions
                  if (_sessions.isNotEmpty) ...[
                    const Text(
                      'Recent Sessions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF7BC77E),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._sessions.take(5).map((session) => _SessionHistoryCard(
                          session: session,
                        )),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  void _startSession(String technique, int defaultDuration) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MeditationSessionScreen(
          technique: technique,
          defaultDuration: defaultDuration,
        ),
      ),
    ).then((_) => _loadData());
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

class _TechniqueCard extends StatelessWidget {
  final String title;
  final String emoji;
  final String description;
  final String benefits;
  final Color color;
  final VoidCallback onStart;

  const _TechniqueCard({
    required this.title,
    required this.emoji,
    required this.description,
    required this.benefits,
    required this.color,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  benefits,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onStart,
            icon: Icon(Icons.play_circle_filled, color: color, size: 40),
          ),
        ],
      ),
    );
  }
}

class _MeditationCard extends StatelessWidget {
  final String title;
  final String emoji;
  final String duration;
  final String description;
  final Color color;
  final VoidCallback onStart;

  const _MeditationCard({
    required this.title,
    required this.emoji,
    required this.duration,
    required this.description,
    required this.color,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    duration,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onStart,
            icon: Icon(Icons.play_arrow, color: color, size: 36),
          ),
        ],
      ),
    );
  }
}

class _SessionHistoryCard extends StatelessWidget {
  final MeditationSession session;

  const _SessionHistoryCard({required this.session});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: session.hasMoodImprovement
              ? const Color(0xFFA8E6CF)
              : const Color(0xFFFFE4E1),
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFA8E6CF).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              session.sessionType == 'breathing'
                  ? Icons.air
                  : Icons.self_improvement,
              color: const Color(0xFF7BC77E),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.technique != null
                      ? session.technique![0].toUpperCase() +
                          session.technique!.substring(1)
                      : 'Session',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF7BC77E),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMM dd, yyyy').format(session.sessionDate),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                session.durationDisplay,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF7BC77E),
                ),
              ),
              if (session.hasMoodImprovement) ...[
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFA8E6CF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.trending_up, size: 12, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'Improved',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

// Meditation Session Screen (Timer)
class MeditationSessionScreen extends StatefulWidget {
  final String technique;
  final int defaultDuration;

  const MeditationSessionScreen({
    super.key,
    required this.technique,
    required this.defaultDuration,
  });

  @override
  State<MeditationSessionScreen> createState() =>
      _MeditationSessionScreenState();
}

class _MeditationSessionScreenState extends State<MeditationSessionScreen> {
  final _service = MentalHealthService();
  Timer? _timer;
  int _remainingSeconds = 0;
  int _totalSeconds = 0;
  bool _isRunning = false;
  String? _moodBefore;
  String? _moodAfter;

  final List<Map<String, String>> _moods = [
    {'name': 'happy', 'emoji': '😊'},
    {'name': 'sad', 'emoji': '😔'},
    {'name': 'anxious', 'emoji': '😰'},
    {'name': 'stressed', 'emoji': '😤'},
    {'name': 'calm', 'emoji': '😌'},
    {'name': 'angry', 'emoji': '😠'},
  ];

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.defaultDuration * 60;
    _remainingSeconds = _totalSeconds;
  }

  void _startTimer() {
    if (_moodBefore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select your mood before starting'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        setState(() => _isRunning = false);
        _showMoodAfterDialog();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
    });
  }

  Future<void> _showMoodAfterDialog() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('How do you feel now?'),
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _moods.map((mood) {
            return GestureDetector(
              onTap: () {
                setState(() => _moodAfter = mood['name']);
                Navigator.pop(context);
                _saveSession();
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFA8E6CF).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(mood['emoji']!, style: const TextStyle(fontSize: 30)),
                    const SizedBox(height: 4),
                    Text(
                      mood['name']![0].toUpperCase() +
                          mood['name']!.substring(1),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Future<void> _saveSession() async {
    final sessionType =
        widget.technique.contains('breathing') ? 'breathing' : 'meditation';

    await _service.logMeditation(
      sessionType: sessionType,
      technique: widget.technique,
      durationMinutes: widget.defaultDuration,
      moodBefore: _moodBefore,
      moodAfter: _moodAfter,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Session completed!'),
          backgroundColor: Color(0xFFA8E6CF),
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    final progress = _totalSeconds > 0
        ? (_totalSeconds - _remainingSeconds) / _totalSeconds
        : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: AppBar(
        title: Text(
          widget.technique[0].toUpperCase() + widget.technique.substring(1),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFA8E6CF),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  kToolbarHeight -
                  48,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Mood Before
                if (_moodBefore == null && !_isRunning) ...[
                  const Text(
                    'How are you feeling?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF7BC77E),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: _moods.map((mood) {
                      final isSelected = _moodBefore == mood['name'];
                      return GestureDetector(
                        onTap: () => setState(() => _moodBefore = mood['name']),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? const Color(0xFFA8E6CF)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? const Color(0xFFA8E6CF)
                                  : const Color(0xFFE0E0E0),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                mood['emoji']!,
                                style: const TextStyle(fontSize: 40),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                mood['name']![0].toUpperCase() +
                                    mood['name']!.substring(1),
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 48),
                ],

                // Timer Circle
                if (_moodBefore != null) ...[
                  const SizedBox(height: 40),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 250,
                        height: 250,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: const Color(0xFFE0E0E0),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFA8E6CF),
                          ),
                        ),
                      ),
                      Column(
                        children: [
                          const Text(
                            '🧘',
                            style: TextStyle(fontSize: 50),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF7BC77E),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_isRunning)
                        ElevatedButton(
                          onPressed: _startTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFA8E6CF),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.play_arrow, size: 28),
                              SizedBox(width: 8),
                              Text(
                                'Start',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ElevatedButton(
                          onPressed: _pauseTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFFCC99),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 16,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.pause, size: 28),
                              SizedBox(width: 8),
                              Text(
                                'Pause',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(width: 16),
                      IconButton(
                        onPressed: _resetTimer,
                        icon: const Icon(Icons.refresh, size: 32),
                        color: const Color(0xFF7BC77E),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
