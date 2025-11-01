import 'package:flutter/material.dart';
import '../services/exercise_wellness_service.dart';
import '../models/wellness_goal.dart';

class WellnessGoalsScreen extends StatefulWidget {
  const WellnessGoalsScreen({super.key});

  @override
  State<WellnessGoalsScreen> createState() => _WellnessGoalsScreenState();
}

class _WellnessGoalsScreenState extends State<WellnessGoalsScreen> {
  final _service = ExerciseWellnessService();
  bool _isLoading = true;
  WellnessGoal? _currentGoal;

  int _dailyWaterGoalMl = 2000;
  int _weeklyWorkoutGoal = 3;
  String _fitnessLevel = 'beginner';
  bool _isPregnant = false;
  bool _isMenstruating = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentGoal();
  }

  Future<void> _loadCurrentGoal() async {
    setState(() => _isLoading = true);
    try {
      final goal = await _service.getWellnessGoal();
      if (goal != null) {
        setState(() {
          _currentGoal = goal;
          _dailyWaterGoalMl = goal.dailyWaterGoalMl;
          _weeklyWorkoutGoal = goal.weeklyWorkoutGoal;
          _fitnessLevel = goal.fitnessLevel ?? 'beginner';
          _isPregnant = goal.isPregnant;
          _isMenstruating = goal.isMenstruating;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading goals: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveGoals() async {
    try {
      await _service.createOrUpdateWellnessGoal(
        dailyWaterGoalMl: _dailyWaterGoalMl,
        weeklyWorkoutGoal: _weeklyWorkoutGoal,
        fitnessLevel: _fitnessLevel,
        isPregnant: _isPregnant,
        isMenstruating: _isMenstruating,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Goals saved successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving goals: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wellness Goals'),
        actions: [
          TextButton(
            onPressed: _saveGoals,
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWaterGoalCard(),
                  const SizedBox(height: 16),
                  _buildWorkoutGoalCard(),
                  const SizedBox(height: 16),
                  _buildFitnessLevelCard(),
                  const SizedBox(height: 16),
                  _buildHealthStatusCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildWaterGoalCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.water_drop, color: Colors.blue[400]),
                const SizedBox(width: 8),
                Text(
                  'Daily Water Goal',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '${(_dailyWaterGoalMl / 1000).toStringAsFixed(1)} Liters',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _dailyWaterGoalMl.toDouble(),
              min: 1000,
              max: 4000,
              divisions: 30,
              label: '${(_dailyWaterGoalMl / 1000).toStringAsFixed(1)}L',
              onChanged: (value) {
                setState(() {
                  _dailyWaterGoalMl = value.round();
                });
              },
            ),
            Text(
              _isPregnant
                  ? 'Recommended: 2.4L for pregnancy'
                  : 'Recommended: 2.0L for general health',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutGoalCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.fitness_center, color: Colors.purple[400]),
                const SizedBox(width: 8),
                Text(
                  'Weekly Workout Goal',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              '$_weeklyWorkoutGoal workouts per week',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: _weeklyWorkoutGoal.toDouble(),
              min: 1,
              max: 7,
              divisions: 6,
              label: '$_weeklyWorkoutGoal workouts',
              onChanged: (value) {
                setState(() {
                  _weeklyWorkoutGoal = value.round();
                });
              },
            ),
            Text(
              'Recommended: 3-5 workouts per week',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFitnessLevelCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up, color: Colors.green[400]),
                const SizedBox(width: 8),
                Text(
                  'Fitness Level',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...['beginner', 'intermediate', 'advanced'].map((level) {
              return RadioListTile<String>(
                title: Text(level[0].toUpperCase() + level.substring(1)),
                value: level,
                groupValue: _fitnessLevel,
                onChanged: (value) {
                  setState(() {
                    _fitnessLevel = value!;
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.health_and_safety, color: Colors.pink[400]),
                const SizedBox(width: 8),
                Text(
                  'Health Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Currently Pregnant'),
              subtitle:
                  const Text('Get pregnancy-safe workout recommendations'),
              value: _isPregnant,
              onChanged: (value) {
                setState(() {
                  _isPregnant = value;
                  if (value && _dailyWaterGoalMl < 2400) {
                    _dailyWaterGoalMl = 2400;
                  }
                });
              },
            ),
            SwitchListTile(
              title: const Text('Currently Menstruating'),
              subtitle:
                  const Text('Get period-appropriate workout suggestions'),
              value: _isMenstruating,
              onChanged: (value) {
                setState(() {
                  _isMenstruating = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}
