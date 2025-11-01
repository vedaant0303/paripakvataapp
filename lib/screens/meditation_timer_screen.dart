import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/custom_app_bar.dart';

class MeditationTimerScreen extends StatefulWidget {
  const MeditationTimerScreen({super.key});

  @override
  State<MeditationTimerScreen> createState() => _MeditationTimerScreenState();
}

class _MeditationTimerScreenState extends State<MeditationTimerScreen>
    with TickerProviderStateMixin {
  int _selectedMeditationIndex = 0;
  bool _isRunning = false;
  int _secondsRemaining = 300; // 5 minutes default
  Timer? _timer;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<MeditationSession> _meditations = [
    MeditationSession(
      name: 'Breathing Meditation',
      duration: 300, // 5 minutes
      description: 'Focus on your breath to calm mind and body',
      color: const Color(0xFF64B5F6),
      icon: Icons.air,
    ),
    MeditationSession(
      name: 'Body Scan',
      duration: 600, // 10 minutes
      description: 'Progressive relaxation through the body',
      color: const Color(0xFF81C784),
      icon: Icons.spa,
    ),
    MeditationSession(
      name: 'Loving-Kindness',
      duration: 300, // 5 minutes
      description: 'Cultivate compassion for self and others',
      color: const Color(0xFFFFB74D),
      icon: Icons.favorite,
    ),
    MeditationSession(
      name: 'Mindfulness',
      duration: 900, // 15 minutes
      description: 'Present moment awareness practice',
      color: const Color(0xFFBA68C8),
      icon: Icons.self_improvement,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _secondsRemaining = _meditations[0].duration;

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        _stopTimer();
        _showCompletionDialog();
      }
    });
  }

  void _pauseTimer() {
    setState(() => _isRunning = false);
    _timer?.cancel();
  }

  void _stopTimer() {
    setState(() {
      _isRunning = false;
      _secondsRemaining = _meditations[_selectedMeditationIndex].duration;
    });
    _timer?.cancel();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.celebration, color: Color(0xFFFF69B4), size: 28),
            SizedBox(width: 12),
            Text('Well Done!'),
          ],
        ),
        content: const Text(
          'You\'ve completed your meditation session. Great job!',
          style: TextStyle(fontSize: 16),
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

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final currentMeditation = _meditations[_selectedMeditationIndex];
    final progress = 1 - (_secondsRemaining / currentMeditation.duration);

    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: const CustomAppBar(
        customTitle: 'Meditation',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Meditation Selection
            _buildMeditationSelector(),

            const SizedBox(height: 32),

            // Timer Circle
            _buildTimerCircle(currentMeditation, progress),

            const SizedBox(height: 32),

            // Controls
            _buildControls(),

            const SizedBox(height: 24),

            // Description
            _buildDescription(currentMeditation),
          ],
        ),
      ),
    );
  }

  Widget _buildMeditationSelector() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _meditations.length,
        itemBuilder: (context, index) {
          final meditation = _meditations[index];
          final isSelected = index == _selectedMeditationIndex;

          return GestureDetector(
            onTap: () {
              if (!_isRunning) {
                setState(() {
                  _selectedMeditationIndex = index;
                  _secondsRemaining = meditation.duration;
                });
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(16),
              width: 120,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        colors: [
                          meditation.color,
                          meditation.color.withOpacity(0.7)
                        ],
                      )
                    : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: meditation.color.withOpacity(isSelected ? 0 : 0.3),
                  width: 2,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: meditation.color.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    meditation.icon,
                    color: isSelected ? Colors.white : meditation.color,
                    size: 32,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${meditation.duration ~/ 60} min',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : meditation.color,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimerCircle(MeditationSession meditation, double progress) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isRunning ? _pulseAnimation.value : 1.0,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  meditation.color.withOpacity(0.2),
                  meditation.color.withOpacity(0.1),
                  Colors.transparent,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: meditation.color.withOpacity(0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Progress Circle
                SizedBox(
                  width: 250,
                  height: 250,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(meditation.color),
                  ),
                ),
                // Time Display
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      meditation.icon,
                      size: 48,
                      color: meditation.color,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _formatTime(_secondsRemaining),
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: meditation.color,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      meditation.name,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Stop Button
        if (_isRunning ||
            _secondsRemaining !=
                _meditations[_selectedMeditationIndex].duration)
          _buildControlButton(
            Icons.stop,
            'Stop',
            Colors.red,
            _stopTimer,
          ),

        const SizedBox(width: 16),

        // Play/Pause Button
        _buildControlButton(
          _isRunning ? Icons.pause : Icons.play_arrow,
          _isRunning ? 'Pause' : 'Start',
          const Color(0xFF81C784),
          _isRunning ? _pauseTimer : _startTimer,
          isLarge: true,
        ),
      ],
    );
  }

  Widget _buildControlButton(
    IconData icon,
    String label,
    Color color,
    VoidCallback onPressed, {
    bool isLarge = false,
  }) {
    final size = isLarge ? 80.0 : 60.0;
    final iconSize = isLarge ? 40.0 : 28.0;

    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [color, color.withOpacity(0.8)],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              borderRadius: BorderRadius.circular(size / 2),
              child: Icon(
                icon,
                color: Colors.white,
                size: iconSize,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(MeditationSession meditation) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: meditation.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.info_outline,
                  color: meditation.color,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'About this meditation',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: meditation.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            meditation.description,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class MeditationSession {
  final String name;
  final int duration;
  final String description;
  final Color color;
  final IconData icon;

  MeditationSession({
    required this.name,
    required this.duration,
    required this.description,
    required this.color,
    required this.icon,
  });
}
