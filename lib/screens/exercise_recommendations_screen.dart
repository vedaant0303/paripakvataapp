import 'package:flutter/material.dart';
import '../services/exercise_wellness_service.dart';
import '../models/exercise_recommendation.dart';

class ExerciseRecommendationsScreen extends StatefulWidget {
  const ExerciseRecommendationsScreen({super.key});

  @override
  State<ExerciseRecommendationsScreen> createState() =>
      _ExerciseRecommendationsScreenState();
}

class _ExerciseRecommendationsScreenState
    extends State<ExerciseRecommendationsScreen> {
  final _service = ExerciseWellnessService();
  bool _isLoading = true;
  List<ExerciseRecommendation> _recommendations = [];
  List<ExerciseRecommendation> _filteredRecommendations = [];
  String? _selectedCategory;

  final List<String> _categories = ['Yoga', 'Cardio', 'Strength', 'Relaxation'];

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
  }

  Future<void> _loadRecommendations() async {
    setState(() => _isLoading = true);
    try {
      final recommendations = await _service.getPersonalizedRecommendations();
      setState(() {
        _recommendations = recommendations;
        _filteredRecommendations = recommendations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading recommendations: $e')),
        );
      }
    }
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      if (category == null) {
        _filteredRecommendations = _recommendations;
      } else {
        _filteredRecommendations =
            _recommendations.where((rec) => rec.category == category).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exercise Recommendations'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildCategoryFilter(),
                Expanded(
                  child: _filteredRecommendations.isEmpty
                      ? _buildEmptyState()
                      : _buildRecommendationsList(),
                ),
              ],
            ),
    );
  }

  Widget _buildCategoryFilter() {
    return Container(
      padding: const EdgeInsets.all(12.0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: FilterChip(
                label: const Text('All'),
                selected: _selectedCategory == null,
                onSelected: (selected) {
                  if (selected) _filterByCategory(null);
                },
              ),
            ),
            ..._categories.map((category) {
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    _filterByCategory(selected ? category : null);
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.fitness_center, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No recommendations available',
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Update your wellness goals for personalized recommendations',
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _filteredRecommendations.length,
      itemBuilder: (context, index) {
        final recommendation = _filteredRecommendations[index];
        return _buildRecommendationCard(recommendation);
      },
    );
  }

  Widget _buildRecommendationCard(ExerciseRecommendation recommendation) {
    Color categoryColor;
    IconData categoryIcon;

    switch (recommendation.category) {
      case 'Yoga':
        categoryColor = Colors.purple;
        categoryIcon = Icons.self_improvement;
        break;
      case 'Cardio':
        categoryColor = Colors.orange;
        categoryIcon = Icons.directions_run;
        break;
      case 'Strength':
        categoryColor = Colors.red;
        categoryIcon = Icons.fitness_center;
        break;
      case 'Relaxation':
        categoryColor = Colors.blue;
        categoryIcon = Icons.spa;
        break;
      default:
        categoryColor = Colors.grey;
        categoryIcon = Icons.sports;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: categoryColor.withOpacity(0.1),
          child: Icon(categoryIcon, color: categoryColor),
        ),
        title: Text(
          recommendation.workoutType,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(recommendation.description),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (recommendation.suitableForPregnancy)
                  Chip(
                    label: const Text('Pregnancy Safe',
                        style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.green[100],
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                if (recommendation.suitableDuringPeriod)
                  Chip(
                    label: const Text('Period Friendly',
                        style: TextStyle(fontSize: 10)),
                    backgroundColor: Colors.pink[100],
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
                if (recommendation.intensity != null)
                  Chip(
                    label: Text(
                      recommendation.intensity![0].toUpperCase() +
                          recommendation.intensity!.substring(1),
                      style: const TextStyle(fontSize: 10),
                    ),
                    backgroundColor:
                        _getIntensityColor(recommendation.intensity!),
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (recommendation.durationMinutes != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Recommended: ${recommendation.durationMinutes} minutes',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (recommendation.caloriesPerMinute != null) ...[
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        '~${recommendation.caloriesPerMinute!.toStringAsFixed(1)} calories/minute',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
                if (recommendation.benefits != null &&
                    recommendation.benefits!.isNotEmpty) ...[
                  const Text(
                    'Benefits:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...recommendation.benefits!.map((benefit) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle,
                              size: 16, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(child: Text(benefit)),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 16),
                ],
                if (recommendation.precautions != null &&
                    recommendation.precautions!.isNotEmpty) ...[
                  const Text(
                    'Precautions:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...recommendation.precautions!.map((precaution) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.warning_amber,
                              size: 16, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(child: Text(precaution)),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getIntensityColor(String intensity) {
    switch (intensity.toLowerCase()) {
      case 'low':
        return Colors.green[100]!;
      case 'moderate':
        return Colors.orange[100]!;
      case 'high':
        return Colors.red[100]!;
      default:
        return Colors.grey[100]!;
    }
  }
}
