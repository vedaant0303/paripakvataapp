import 'package:flutter/material.dart';
import 'dart:async';
import '../widgets/custom_app_bar.dart';

class MentalWellnessExercisesScreen extends StatefulWidget {
  const MentalWellnessExercisesScreen({super.key});

  @override
  State<MentalWellnessExercisesScreen> createState() =>
      _MentalWellnessExercisesScreenState();
}

class _MentalWellnessExercisesScreenState
    extends State<MentalWellnessExercisesScreen> {
  final List<Exercise> exercises = [
    Exercise(
      id: 'breathing_1',
      name: 'Deep Breathing',
      type: ExerciseType.breathing,
      description:
          'A simple yet powerful breathing technique to reduce stress and anxiety instantly.',
      duration: 300, // 5 minutes default
      instructions: [
        'Find a comfortable seated position',
        'Close your eyes gently',
        'Breathe in slowly through your nose for 4 counts',
        'Hold your breath for 4 counts',
        'Exhale slowly through your mouth for 6 counts',
        'Repeat this cycle continuously',
      ],
      impacts: [
        'Reduces stress and anxiety',
        'Lowers blood pressure',
        'Improves focus and concentration',
        'Promotes relaxation',
        'Enhances oxygen flow to the brain',
      ],
      imagePath:
          'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=400',
    ),
    Exercise(
      id: 'breathing_2',
      name: 'Box Breathing',
      type: ExerciseType.breathing,
      description:
          'Also known as square breathing, used by Navy SEALs to stay calm under pressure.',
      duration: 240, // 4 minutes default
      instructions: [
        'Sit upright in a comfortable position',
        'Exhale completely to empty your lungs',
        'Inhale through your nose for 4 counts',
        'Hold your breath for 4 counts',
        'Exhale through your mouth for 4 counts',
        'Hold empty for 4 counts',
        'Repeat the cycle',
      ],
      impacts: [
        'Reduces stress hormones',
        'Improves emotional control',
        'Enhances mental clarity',
        'Regulates nervous system',
        'Increases performance under pressure',
      ],
      imagePath:
          'https://images.unsplash.com/photo-1545389336-cf090694435e?w=400',
    ),
    Exercise(
      id: 'breathing_3',
      name: '4-7-8 Breathing',
      type: ExerciseType.breathing,
      description:
          'A natural tranquilizer for the nervous system, perfect for sleep and anxiety relief.',
      duration: 180, // 3 minutes default
      instructions: [
        'Sit with your back straight',
        'Place the tip of your tongue behind your upper front teeth',
        'Exhale completely through your mouth',
        'Close your mouth and inhale through nose for 4 counts',
        'Hold your breath for 7 counts',
        'Exhale completely through mouth for 8 counts',
        'Repeat 4 times',
      ],
      impacts: [
        'Promotes better sleep',
        'Reduces anxiety quickly',
        'Calms racing thoughts',
        'Lowers stress response',
        'Improves overall wellbeing',
      ],
      imagePath:
          'https://images.unsplash.com/photo-1593811167562-9cef47bfc4d7?w=400',
    ),
    Exercise(
      id: 'meditation_1',
      name: 'Mindfulness Meditation',
      type: ExerciseType.meditation,
      description:
          'Practice being present in the moment, observing thoughts without judgment.',
      duration: 600, // 10 minutes default
      instructions: [
        'Sit comfortably with a straight back',
        'Close your eyes or maintain a soft gaze',
        'Focus on your natural breath',
        'Notice thoughts as they arise',
        'Gently return focus to your breath',
        'Observe sensations in your body',
        'Continue with compassion for yourself',
      ],
      impacts: [
        'Increases self-awareness',
        'Reduces emotional reactivity',
        'Improves attention span',
        'Enhances emotional health',
        'Reduces symptoms of depression',
      ],
      imagePath:
          'https://images.unsplash.com/photo-1499209974431-9dddcece7f88?w=400',
    ),
    Exercise(
      id: 'meditation_2',
      name: 'Body Scan Meditation',
      type: ExerciseType.meditation,
      description:
          'Systematically focus attention on different parts of your body to release tension.',
      duration: 900, // 15 minutes default
      instructions: [
        'Lie down or sit comfortably',
        'Close your eyes and take deep breaths',
        'Focus on your toes, notice any sensations',
        'Slowly move attention up through feet, legs',
        'Continue through torso, arms, hands',
        'Move to neck, face, and head',
        'Notice and release any tension',
      ],
      impacts: [
        'Releases physical tension',
        'Improves body awareness',
        'Reduces chronic pain',
        'Promotes deep relaxation',
        'Enhances mind-body connection',
      ],
      imagePath:
          'https://images.unsplash.com/photo-1506126613408-eca07ce68773?w=400',
    ),
    Exercise(
      id: 'meditation_3',
      name: 'Loving-Kindness Meditation',
      type: ExerciseType.meditation,
      description:
          'Cultivate compassion and positive emotions towards yourself and others.',
      duration: 720, // 12 minutes default
      instructions: [
        'Sit comfortably and close your eyes',
        'Take a few deep, calming breaths',
        'Repeat: "May I be happy, healthy, and peaceful"',
        'Extend wishes to a loved one',
        'Extend to a neutral person',
        'Extend to someone difficult',
        'Extend to all beings everywhere',
      ],
      impacts: [
        'Increases positive emotions',
        'Reduces negative emotions',
        'Improves empathy and compassion',
        'Enhances social connections',
        'Decreases self-criticism',
      ],
      imagePath:
          'https://images.unsplash.com/photo-1512820790803-83ca734da794?w=400',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const CustomAppBar(customTitle: 'Mental Wellness Exercises'),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFE3F2FD), Color(0xFFBBDEFB)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF42A5F5).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.self_improvement,
                            size: 60, color: Colors.white),
                        SizedBox(height: 12),
                        Text(
                          'Find Your Inner Peace',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Practice breathing and meditation exercises to reduce stress and improve mental wellbeing',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Breathing Exercises Section
                  _buildSectionHeader('Breathing Exercises', Icons.air),
                  const SizedBox(height: 12),
                  ...exercises
                      .where((e) => e.type == ExerciseType.breathing)
                      .map((exercise) => _buildExerciseCard(exercise)),

                  const SizedBox(height: 24),

                  // Meditation Exercises Section
                  _buildSectionHeader('Meditation Exercises', Icons.spa),
                  const SizedBox(height: 12),
                  ...exercises
                      .where((e) => e.type == ExerciseType.meditation)
                      .map((exercise) => _buildExerciseCard(exercise)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF1E88E5), size: 28),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseCard(Exercise exercise) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _showExerciseDetails(exercise),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Image
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    exercise.imagePath,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF42A5F5).withOpacity(0.7),
                              const Color(0xFF1E88E5),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Icon(Icons.self_improvement,
                            color: Colors.white, size: 40),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exercise.description,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${exercise.duration ~/ 60} min',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: exercise.type == ExerciseType.breathing
                                ? const Color(0xFFE3F2FD)
                                : const Color(0xFFF3E5F5),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            exercise.type == ExerciseType.breathing
                                ? 'Breathing'
                                : 'Meditation',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: exercise.type == ExerciseType.breathing
                                  ? const Color(0xFF1E88E5)
                                  : const Color(0xFF8E24AA),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  void _showExerciseDetails(Exercise exercise) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseDetailScreen(exercise: exercise),
      ),
    );
  }
}

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  Timer? _timer;
  int _remainingSeconds = 0;
  bool _isRunning = false;
  int _customDuration = 0;

  @override
  void initState() {
    super.initState();
    _remainingSeconds = widget.exercise.duration;
    _customDuration = widget.exercise.duration;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
      _remainingSeconds = _customDuration;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
          _isRunning = false;
          _showCompletionDialog();
        }
      });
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
      _remainingSeconds = _customDuration;
    });
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.celebration, color: Color(0xFF4CAF50), size: 28),
            SizedBox(width: 8),
            Text('Well Done!'),
          ],
        ),
        content: const Text(
          'You\'ve completed this exercise. Keep up the great work on your wellness journey!',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _showTimerSettings() {
    int minutes = _customDuration ~/ 60;
    int seconds = _customDuration % 60;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Set Timer Duration'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Minutes
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          setDialogState(() {
                            if (minutes < 60) minutes++;
                          });
                        },
                        icon: const Icon(Icons.add_circle, size: 32),
                        color: const Color(0xFF1E88E5),
                      ),
                      Container(
                        width: 60,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          minutes.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setDialogState(() {
                            if (minutes > 0) minutes--;
                          });
                        },
                        icon: const Icon(Icons.remove_circle, size: 32),
                        color: const Color(0xFF1E88E5),
                      ),
                      const Text('Minutes', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  const SizedBox(width: 20),
                  const Text(':',
                      style:
                          TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 20),
                  // Seconds
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          setDialogState(() {
                            if (seconds < 59) {
                              seconds++;
                            } else {
                              seconds = 0;
                              if (minutes < 60) minutes++;
                            }
                          });
                        },
                        icon: const Icon(Icons.add_circle, size: 32),
                        color: const Color(0xFF1E88E5),
                      ),
                      Container(
                        width: 60,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          seconds.toString().padLeft(2, '0'),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setDialogState(() {
                            if (seconds > 0) {
                              seconds--;
                            } else if (minutes > 0) {
                              seconds = 59;
                              minutes--;
                            }
                          });
                        },
                        icon: const Icon(Icons.remove_circle, size: 32),
                        color: const Color(0xFF1E88E5),
                      ),
                      const Text('Seconds', style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _customDuration = (minutes * 60) + seconds;
                  _remainingSeconds = _customDuration;
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E88E5),
                foregroundColor: Colors.white,
              ),
              child: const Text('Set'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const CustomAppBar(customTitle: 'Exercise Details'),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        widget.exercise.imagePath,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF42A5F5).withOpacity(0.7),
                                  const Color(0xFF1E88E5),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Icon(Icons.self_improvement,
                                color: Colors.white, size: 80),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  Text(
                    widget.exercise.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Type badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: widget.exercise.type == ExerciseType.breathing
                          ? const Color(0xFFE3F2FD)
                          : const Color(0xFFF3E5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.exercise.type == ExerciseType.breathing
                          ? '🌬️ Breathing Exercise'
                          : '🧘 Meditation Exercise',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.exercise.type == ExerciseType.breathing
                            ? const Color(0xFF1E88E5)
                            : const Color(0xFF8E24AA),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Description
                  Text(
                    widget.exercise.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Timer Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF42A5F5).withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Timer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _formatTime(_remainingSeconds),
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Settings button
                            IconButton(
                              onPressed: _isRunning ? null : _showTimerSettings,
                              icon: const Icon(Icons.settings),
                              color: Colors.white,
                              iconSize: 28,
                              tooltip: 'Set Duration',
                            ),
                            const SizedBox(width: 16),
                            // Play/Pause button
                            ElevatedButton(
                              onPressed: _isRunning ? _pauseTimer : _startTimer,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF1E88E5),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 32, vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(_isRunning
                                      ? Icons.pause
                                      : Icons.play_arrow),
                                  const SizedBox(width: 8),
                                  Text(
                                    _isRunning ? 'Pause' : 'Start',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Reset button
                            IconButton(
                              onPressed: _resetTimer,
                              icon: const Icon(Icons.replay),
                              color: Colors.white,
                              iconSize: 28,
                              tooltip: 'Reset',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Instructions
                  const Text(
                    'Instructions',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.exercise.instructions.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E88E5),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Text(
                                '${entry.key + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              entry.value,
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[800],
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),

                  // Impacts
                  const Text(
                    'Benefits & Impacts',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...widget.exercise.impacts.map((impact) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF4CAF50).withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              color: Color(0xFF4CAF50), size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              impact,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum ExerciseType { breathing, meditation }

class Exercise {
  final String id;
  final String name;
  final ExerciseType type;
  final String description;
  final int duration; // in seconds
  final List<String> instructions;
  final List<String> impacts;
  final String imagePath;

  Exercise({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.duration,
    required this.instructions,
    required this.impacts,
    required this.imagePath,
  });
}
