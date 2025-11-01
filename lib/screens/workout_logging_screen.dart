import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/exercise_wellness_service.dart';
import '../models/workout_session.dart';

class WorkoutLoggingScreen extends StatefulWidget {
  const WorkoutLoggingScreen({super.key});

  @override
  State<WorkoutLoggingScreen> createState() => _WorkoutLoggingScreenState();
}

class _WorkoutLoggingScreenState extends State<WorkoutLoggingScreen> {
  final _service = ExerciseWellnessService();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  List<WorkoutSession> _recentWorkouts = [];

  String _selectedWorkoutType = 'Walking';
  int _durationMinutes = 30;
  String _selectedIntensity = 'moderate';
  String _notes = '';
  DateTime _selectedDate = DateTime.now();

  final List<String> _workoutTypes = [
    'Walking',
    'Swimming',
    'Cycling',
    'Dancing',
    'Prenatal Yoga',
    'Gentle Yoga',
    'Vinyasa Yoga',
    'Light Weights',
    'Bodyweight Exercises',
    'Resistance Bands',
    'Meditation',
    'Stretching',
    'Pilates',
  ];

  final List<String> _intensities = ['low', 'moderate', 'high'];

  @override
  void initState() {
    super.initState();
    _loadRecentWorkouts();
  }

  Future<void> _loadRecentWorkouts() async {
    try {
      final workouts = await _service.getWorkoutSessions();
      setState(() {
        _recentWorkouts = workouts.take(5).toList();
      });
    } catch (e) {
      print('Error loading workouts: $e');
    }
  }

  Future<void> _logWorkout() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _service.logWorkout(
        workoutType: _selectedWorkoutType,
        durationMinutes: _durationMinutes,
        intensity: _selectedIntensity,
        notes: _notes.isEmpty ? null : _notes,
        workoutDate: _selectedDate,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workout logged successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error logging workout: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Workout'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWorkoutTypeSelector(),
              const SizedBox(height: 20),
              _buildDurationInput(),
              const SizedBox(height: 20),
              _buildIntensitySelector(),
              const SizedBox(height: 20),
              _buildDateSelector(),
              const SizedBox(height: 20),
              _buildNotesInput(),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _logWorkout,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text('Log Workout'),
                ),
              ),
              const SizedBox(height: 24),
              if (_recentWorkouts.isNotEmpty) _buildRecentWorkouts(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWorkoutTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Workout Type',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedWorkoutType,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: _workoutTypes.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(type),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedWorkoutType = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDurationInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Duration: $_durationMinutes minutes',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Slider(
          value: _durationMinutes.toDouble(),
          min: 5,
          max: 120,
          divisions: 23,
          label: '$_durationMinutes min',
          onChanged: (value) {
            setState(() {
              _durationMinutes = value.round();
            });
          },
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('5 min', style: TextStyle(color: Colors.grey[600])),
            Text('120 min', style: TextStyle(color: Colors.grey[600])),
          ],
        ),
      ],
    );
  }

  Widget _buildIntensitySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Intensity',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: _intensities.map((intensity) {
            final isSelected = _selectedIntensity == intensity;
            Color color;
            IconData icon;

            switch (intensity) {
              case 'low':
                color = Colors.green;
                icon = Icons.speed;
                break;
              case 'moderate':
                color = Colors.orange;
                icon = Icons.speed;
                break;
              case 'high':
                color = Colors.red;
                icon = Icons.speed;
                break;
              default:
                color = Colors.grey;
                icon = Icons.speed;
            }

            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: FilterChip(
                  label: Text(
                    intensity[0].toUpperCase() + intensity.substring(1),
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                    ),
                  ),
                  avatar: Icon(
                    icon,
                    size: 18,
                    color: isSelected ? Colors.white : color,
                  ),
                  selected: isSelected,
                  selectedColor: color,
                  onSelected: (selected) {
                    setState(() {
                      _selectedIntensity = intensity;
                    });
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDateSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              setState(() {
                _selectedDate = date;
              });
            }
          },
          child: InputDecorator(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate)),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotesInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Notes (Optional)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextFormField(
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'How did you feel? Any observations?',
            contentPadding: EdgeInsets.all(12),
          ),
          maxLines: 3,
          onChanged: (value) {
            _notes = value;
          },
        ),
      ],
    );
  }

  Widget _buildRecentWorkouts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Workouts',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _recentWorkouts.length,
          itemBuilder: (context, index) {
            final workout = _recentWorkouts[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.purple[100],
                  child: Icon(Icons.fitness_center, color: Colors.purple[700]),
                ),
                title: Text(workout.workoutType),
                subtitle: Text(
                  '${workout.durationMinutes} min • ${workout.intensity} • ${DateFormat('MMM d').format(workout.workoutDate)}',
                ),
                trailing: Text(
                  '${workout.estimatedCalories} cal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
