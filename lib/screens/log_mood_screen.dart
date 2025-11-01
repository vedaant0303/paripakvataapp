import 'package:flutter/material.dart';
import '../services/mental_health_service.dart';
import '../models/mental_health_models.dart';

class LogMoodScreen extends StatefulWidget {
  const LogMoodScreen({super.key});

  @override
  State<LogMoodScreen> createState() => _LogMoodScreenState();
}

class _LogMoodScreenState extends State<LogMoodScreen> {
  final _service = MentalHealthService();
  final _notesController = TextEditingController();

  String? _selectedMood;
  double _moodIntensity = 5;
  String _energyLevel = 'medium';
  String _sleepQuality = 'good';
  double _stressLevel = 5;
  List<String> _selectedTriggers = [];
  List<MoodTrigger> _allTriggers = [];
  bool _isLoading = false;

  final List<Map<String, String>> _moods = [
    {'name': 'happy', 'emoji': '😊', 'color': '4CAF50'},
    {'name': 'sad', 'emoji': '😔', 'color': '2196F3'},
    {'name': 'anxious', 'emoji': '😰', 'color': 'FF9800'},
    {'name': 'stressed', 'emoji': '😤', 'color': 'FF9800'},
    {'name': 'calm', 'emoji': '😌', 'color': 'A8E6CF'},
    {'name': 'angry', 'emoji': '😠', 'color': 'F44336'},
    {'name': 'depressed', 'emoji': '😢', 'color': '9C27B0'},
    {'name': 'excited', 'emoji': '🤗', 'color': 'FFEB3B'},
    {'name': 'overwhelmed', 'emoji': '😵', 'color': 'FF5722'},
  ];

  @override
  void initState() {
    super.initState();
    _loadTriggers();
    _loadTodayMood();
  }

  Future<void> _loadTriggers() async {
    final triggers = await _service.getAllTriggers();
    setState(() => _allTriggers = triggers);
  }

  Future<void> _loadTodayMood() async {
    final todayMood = await _service.getTodayMood();
    if (todayMood != null) {
      setState(() {
        _selectedMood = todayMood.mood;
        _moodIntensity = (todayMood.moodIntensity ?? 5).toDouble();
        _energyLevel = todayMood.energyLevel ?? 'medium';
        _sleepQuality = todayMood.sleepQuality ?? 'good';
        _stressLevel = (todayMood.stressLevel ?? 5).toDouble();
        _selectedTriggers = todayMood.triggers ?? [];
        _notesController.text = todayMood.notes ?? '';
      });
    }
  }

  Future<void> _saveMood() async {
    if (_selectedMood == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a mood'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _service.logMood(
        mood: _selectedMood!,
        moodIntensity: _moodIntensity.round(),
        energyLevel: _energyLevel,
        sleepQuality: _sleepQuality,
        stressLevel: _stressLevel.round(),
        triggers: _selectedTriggers.isEmpty ? null : _selectedTriggers,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Mood logged successfully!'),
            backgroundColor: Color(0xFF4CAF50),
          ),
        );
        Navigator.pop(context, true);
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
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF3F0),
      appBar: AppBar(
        title: const Text(
          '📝 Log Your Mood',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFB8A4F5),
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveMood,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFB8A4F5),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mood Selection
                  const Text(
                    'How are you feeling today?',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9B7EDE),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _moods.map((mood) {
                      final isSelected = _selectedMood == mood['name'];
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedMood = mood['name']),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(int.parse('0xFF${mood['color']}'))
                                    .withOpacity(0.2)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? Color(int.parse('0xFF${mood['color']}'))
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
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Color(int.parse('0xFF${mood['color']}'))
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 32),

                  // Mood Intensity
                  const Text(
                    'Mood Intensity',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9B7EDE),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Low', style: TextStyle(fontSize: 12)),
                            Text(
                              _moodIntensity.round().toString(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFB8A4F5),
                              ),
                            ),
                            const Text('High', style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        Slider(
                          value: _moodIntensity,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          activeColor: const Color(0xFFB8A4F5),
                          onChanged: (value) =>
                              setState(() => _moodIntensity = value),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Energy Level
                  const Text(
                    'Energy Level',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9B7EDE),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _EnergyChip(
                        label: '🔋 Low',
                        value: 'low',
                        isSelected: _energyLevel == 'low',
                        onTap: () => setState(() => _energyLevel = 'low'),
                      ),
                      const SizedBox(width: 8),
                      _EnergyChip(
                        label: '⚡ Medium',
                        value: 'medium',
                        isSelected: _energyLevel == 'medium',
                        onTap: () => setState(() => _energyLevel = 'medium'),
                      ),
                      const SizedBox(width: 8),
                      _EnergyChip(
                        label: '🚀 High',
                        value: 'high',
                        isSelected: _energyLevel == 'high',
                        onTap: () => setState(() => _energyLevel = 'high'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Sleep Quality
                  const Text(
                    'Sleep Quality',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9B7EDE),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SleepChip(
                          label: '😴 Poor',
                          value: 'poor',
                          isSelected: _sleepQuality == 'poor',
                          onTap: () => setState(() => _sleepQuality = 'poor'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SleepChip(
                          label: '😐 Fair',
                          value: 'fair',
                          isSelected: _sleepQuality == 'fair',
                          onTap: () => setState(() => _sleepQuality = 'fair'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SleepChip(
                          label: '😊 Good',
                          value: 'good',
                          isSelected: _sleepQuality == 'good',
                          onTap: () => setState(() => _sleepQuality = 'good'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SleepChip(
                          label: '😍 Excellent',
                          value: 'excellent',
                          isSelected: _sleepQuality == 'excellent',
                          onTap: () =>
                              setState(() => _sleepQuality = 'excellent'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Stress Level
                  const Text(
                    'Stress Level',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9B7EDE),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('😌 Calm',
                                style: TextStyle(fontSize: 12)),
                            Text(
                              _stressLevel.round().toString(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFCC99),
                              ),
                            ),
                            const Text('😰 Stressed',
                                style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        Slider(
                          value: _stressLevel,
                          min: 1,
                          max: 10,
                          divisions: 9,
                          activeColor: const Color(0xFFFFCC99),
                          onChanged: (value) =>
                              setState(() => _stressLevel = value),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Triggers
                  if (_allTriggers.isNotEmpty) ...[
                    const Text(
                      'What affected your mood?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF9B7EDE),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _allTriggers.take(12).map((trigger) {
                        final isSelected =
                            _selectedTriggers.contains(trigger.triggerName);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedTriggers.remove(trigger.triggerName);
                              } else {
                                _selectedTriggers.add(trigger.triggerName);
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFFB8A4F5)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFB8A4F5)
                                    : const Color(0xFFE0E0E0),
                              ),
                            ),
                            child: Text(
                              trigger.displayName,
                              style: TextStyle(
                                fontSize: 13,
                                color:
                                    isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Notes
                  const Text(
                    'Notes (optional)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9B7EDE),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: _notesController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Any additional thoughts or notes...',
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
}

class _EnergyChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const _EnergyChip({
    required this.label,
    required this.value,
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
            color: isSelected ? const Color(0xFFA8E6CF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFA8E6CF)
                  : const Color(0xFFE0E0E0),
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SleepChip extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final VoidCallback onTap;

  const _SleepChip({
    required this.label,
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFFB6C1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? const Color(0xFFFFB6C1) : const Color(0xFFE0E0E0),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }
}
