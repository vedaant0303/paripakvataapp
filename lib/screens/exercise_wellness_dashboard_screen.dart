import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/exercise_wellness_service.dart';
import 'workout_logging_screen.dart';
import 'hydration_tracker_screen.dart';
import 'exercise_recommendations_screen.dart';
import 'wellness_goals_screen.dart';

class ExerciseWellnessDashboardScreen extends StatefulWidget {
  const ExerciseWellnessDashboardScreen({super.key});

  @override
  State<ExerciseWellnessDashboardScreen> createState() =>
      _ExerciseWellnessDashboardScreenState();
}

class _ExerciseWellnessDashboardScreenState
    extends State<ExerciseWellnessDashboardScreen> {
  final _service = ExerciseWellnessService();
  bool _isLoading = true;
  Map<String, dynamic> _weeklyWorkoutSummary = {};
  Map<String, dynamic> _hydrationProgress = {};
  int _todayCaloriesBurned = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final summary = await _service.getWeeklyWorkoutSummary();
      final hydration = await _service.getHydrationProgress();
      final balance = await _service.getCalorieBalance();

      setState(() {
        _weeklyWorkoutSummary = summary;
        _hydrationProgress = hydration;
        _todayCaloriesBurned = balance['caloriesBurned'] as int;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise & Wellness'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const WellnessGoalsScreen()),
              ).then((_) => _loadDashboardData());
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildTodayOverview(),
                    const SizedBox(height: 20),
                    _buildWeeklyProgress(),
                    const SizedBox(height: 20),
                    _buildQuickActions(),
                    const SizedBox(height: 20),
                    _buildHydrationCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTodayOverview() {
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              today,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatBox(
                  icon: Icons.local_fire_department,
                  label: 'Calories',
                  value: _todayCaloriesBurned.toString(),
                  color: Colors.orange,
                ),
                _buildStatBox(
                  icon: Icons.fitness_center,
                  label: 'Workouts',
                  value:
                      (_weeklyWorkoutSummary['totalWorkouts'] ?? 0).toString(),
                  color: Colors.purple,
                ),
                _buildStatBox(
                  icon: Icons.water_drop,
                  label: 'Water',
                  value:
                      '${((_hydrationProgress['currentMl'] ?? 0) / 1000).toStringAsFixed(1)}L',
                  color: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyProgress() {
    final totalWorkouts = _weeklyWorkoutSummary['totalWorkouts'] ?? 0;
    final weeklyGoal = _weeklyWorkoutSummary['weeklyGoal'] ?? 3;
    final progress = (totalWorkouts / weeklyGoal).clamp(0.0, 1.0);
    final goalMet = _weeklyWorkoutSummary['goalMet'] ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weekly Goal Progress',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (goalMet)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'Goal Met!',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 12,
                      backgroundColor: Colors.grey[200],
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.green[400]!),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$totalWorkouts/$weeklyGoal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Total minutes this week: ${_weeklyWorkoutSummary['totalMinutes'] ?? 0}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.add_circle,
                label: 'Log Workout',
                color: Colors.purple,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const WorkoutLoggingScreen()),
                  ).then((_) => _loadDashboardData());
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionCard(
                icon: Icons.lightbulb,
                label: 'Browse Workouts',
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            const ExerciseRecommendationsScreen()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: color, size: 40),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHydrationCard() {
    final currentMl = _hydrationProgress['currentMl'] ?? 0;
    final goalMl = _hydrationProgress['goalMl'] ?? 2000;
    final progress = (_hydrationProgress['progress'] ?? 0.0).clamp(0.0, 1.0);
    final goalMet = _hydrationProgress['goalMet'] ?? false;

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const HydrationTrackerScreen()),
          ).then((_) => _loadDashboardData());
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.water_drop, color: Colors.blue[400]),
                      const SizedBox(width: 8),
                      Text(
                        'Hydration',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  if (goalMet)
                    const Icon(Icons.check_circle, color: Colors.green),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 16,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[400]!),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${(currentMl / 1000).toStringAsFixed(1)}L / ${(goalMl / 1000).toStringAsFixed(1)}L',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap to log water intake',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
