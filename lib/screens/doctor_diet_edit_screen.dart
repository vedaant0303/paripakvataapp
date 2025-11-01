import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/diet_plan.dart';
import '../models/health_profile.dart';

class DoctorDietEditScreen extends StatefulWidget {
  final String patientUserId;
  final String patientName;

  const DoctorDietEditScreen({
    super.key,
    required this.patientUserId,
    required this.patientName,
  });

  @override
  State<DoctorDietEditScreen> createState() => _DoctorDietEditScreenState();
}

class _DoctorDietEditScreenState extends State<DoctorDietEditScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  DietPlan? _dietPlan;
  HealthProfile? _healthProfile;
  bool _isLoading = true;
  int _selectedDay = 1;

  @override
  void initState() {
    super.initState();
    _loadPatientData();
  }

  Future<void> _loadPatientData() async {
    setState(() => _isLoading = true);
    try {
      // Load health profile
      final profileResponse = await _supabase
          .from('womens_health_profiles')
          .select()
          .eq('user_id', widget.patientUserId)
          .order('created_at', ascending: false)
          .limit(1);

      if (profileResponse.isNotEmpty) {
        _healthProfile = HealthProfile.fromJson(profileResponse[0]);
      }

      // Load active diet plan
      final planResponse = await _supabase
          .from('womens_diet_plans')
          .select()
          .eq('user_id', widget.patientUserId)
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(1);

      if (planResponse.isNotEmpty) {
        _dietPlan = DietPlan.fromJson(planResponse[0]);
      }

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load patient data: $e');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Diet Plan - ${widget.patientName}'),
        backgroundColor: const Color(0xFF667EEA),
        foregroundColor: Colors.white,
        actions: [
          if (_dietPlan != null)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showPatientInfo(),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_healthProfile == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_off, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Patient has not created a health profile yet'),
          ],
        ),
      );
    }

    if (_dietPlan == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.food_bank_outlined, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Patient does not have an active diet plan'),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Patient Info Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _dietPlan!.planName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Patient: ${widget.patientName}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${_dietPlan!.totalCalories}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'kcal/day',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Day Selector
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemCount: _dietPlan!.durationDays,
            itemBuilder: (context, index) {
              final day = index + 1;
              final isSelected = day == _selectedDay;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedDay = day),
                  child: Container(
                    width: 50,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
                            )
                          : null,
                      color: isSelected ? null : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        'Day\n$day',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Meals List
        Expanded(
          child: _buildEditableMealsList(),
        ),

        // Save Button
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: ElevatedButton.icon(
            onPressed: () => _saveDietPlan(),
            icon: const Icon(Icons.save, color: Colors.white),
            label: const Text('Save Changes'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditableMealsList() {
    final dayKey = 'day_$_selectedDay';
    final dayMeals = _dietPlan!.dailyMeals[dayKey];

    if (dayMeals == null) {
      return const Center(child: Text('No meals for this day'));
    }

    final mealTypes = [
      'breakfast',
      'mid_morning',
      'lunch',
      'evening_snack',
      'dinner'
    ];

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: mealTypes.length,
      itemBuilder: (context, index) {
        final mealType = mealTypes[index];
        final meals = dayMeals[mealType];

        return _buildEditableMealCard(mealType, meals);
      },
    );
  }

  Widget _buildEditableMealCard(String mealType, dynamic meals) {
    final mealsList = meals is List ? meals : [];
    final formattedMealType = mealType
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(_getMealIcon(mealType), color: _getMealColor(mealType)),
        title: Text(
          formattedMealType,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.add_circle, color: Colors.green),
          onPressed: () => _addMealItem(mealType),
        ),
        children: [
          ...mealsList.asMap().entries.map((entry) {
            final index = entry.key;
            final meal = entry.value;
            return _buildEditableMealItem(mealType, index, meal);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEditableMealItem(String mealType, int index, dynamic meal) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  meal['food'] ?? 'Unknown',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                onPressed: () => _editMealItem(mealType, index, meal),
              ),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                onPressed: () => _deleteMealItem(mealType, index),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            meal['quantity'] ?? 'As needed',
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              _buildNutrientChip('${meal['calories']} kcal', Colors.green),
              _buildNutrientChip('P: ${meal['protein']}g', Colors.orange),
              _buildNutrientChip('C: ${meal['carbs']}g', Colors.blue),
              _buildNutrientChip('F: ${meal['fats']}g', Colors.amber),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNutrientChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color.withOpacity(0.8),
        ),
      ),
    );
  }

  IconData _getMealIcon(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Icons.breakfast_dining;
      case 'lunch':
        return Icons.lunch_dining;
      case 'dinner':
        return Icons.dinner_dining;
      default:
        return Icons.fastfood;
    }
  }

  Color _getMealColor(String mealType) {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return Colors.orange;
      case 'lunch':
        return Colors.green;
      case 'dinner':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  void _addMealItem(String mealType) {
    _showMealDialog(mealType: mealType, isEdit: false);
  }

  void _editMealItem(String mealType, int index, Map<String, dynamic> meal) {
    _showMealDialog(
      mealType: mealType,
      isEdit: true,
      index: index,
      existingMeal: meal,
    );
  }

  void _showMealDialog({
    required String mealType,
    required bool isEdit,
    int? index,
    Map<String, dynamic>? existingMeal,
  }) {
    final foodController =
        TextEditingController(text: existingMeal?['food'] ?? '');
    final quantityController =
        TextEditingController(text: existingMeal?['quantity'] ?? '');
    final caloriesController = TextEditingController(
        text: existingMeal?['calories']?.toString() ?? '');
    final proteinController =
        TextEditingController(text: existingMeal?['protein']?.toString() ?? '');
    final carbsController =
        TextEditingController(text: existingMeal?['carbs']?.toString() ?? '');
    final fatsController =
        TextEditingController(text: existingMeal?['fats']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEdit ? 'Edit Meal' : 'Add Meal'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: foodController,
                decoration: const InputDecoration(
                  labelText: 'Food Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: caloriesController,
                decoration: const InputDecoration(
                  labelText: 'Calories',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: proteinController,
                      decoration: const InputDecoration(
                        labelText: 'Protein (g)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: carbsController,
                      decoration: const InputDecoration(
                        labelText: 'Carbs (g)',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: fatsController,
                decoration: const InputDecoration(
                  labelText: 'Fats (g)',
                  border: OutlineInputBorder(),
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
            onPressed: () {
              if (foodController.text.isEmpty) {
                _showError('Food name is required');
                return;
              }

              final newMeal = {
                'food': foodController.text,
                'quantity': quantityController.text.isEmpty
                    ? 'As needed'
                    : quantityController.text,
                'calories': int.tryParse(caloriesController.text) ?? 0,
                'protein': int.tryParse(proteinController.text) ?? 0,
                'carbs': int.tryParse(carbsController.text) ?? 0,
                'fats': int.tryParse(fatsController.text) ?? 0,
              };

              setState(() {
                final dayKey = 'day_$_selectedDay';
                final dayMeals = Map<String, dynamic>.from(
                    _dietPlan!.dailyMeals[dayKey] ?? {});
                final mealsList =
                    List<Map<String, dynamic>>.from(dayMeals[mealType] ?? []);

                if (isEdit && index != null) {
                  mealsList[index] = newMeal;
                } else {
                  mealsList.add(newMeal);
                }

                dayMeals[mealType] = mealsList;
                _dietPlan!.dailyMeals[dayKey] = dayMeals;
              });

              Navigator.pop(context);
            },
            child: Text(isEdit ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  void _deleteMealItem(String mealType, int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal?'),
        content: const Text('Are you sure you want to delete this meal item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final dayKey = 'day_$_selectedDay';
                final dayMeals = Map<String, dynamic>.from(
                    _dietPlan!.dailyMeals[dayKey] ?? {});
                final mealsList =
                    List<Map<String, dynamic>>.from(dayMeals[mealType] ?? []);

                mealsList.removeAt(index);
                dayMeals[mealType] = mealsList;
                _dietPlan!.dailyMeals[dayKey] = dayMeals;
              });

              Navigator.pop(context);
              _showSuccess('Meal deleted');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveDietPlan() async {
    try {
      // Get current doctor ID
      final doctorResponse = await _supabase
          .from('doctors')
          .select('id')
          .eq('user_id', _supabase.auth.currentUser!.id)
          .single();

      final doctorId = doctorResponse['id'];

      // Update diet plan
      await _supabase.from('womens_diet_plans').update({
        'daily_meals': _dietPlan!.dailyMeals,
        'doctor_edited': true,
        'edited_by_doctor_id': doctorId,
        'last_edited_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', _dietPlan!.id!);

      _showSuccess('Diet plan updated successfully!');
    } catch (e) {
      _showError('Failed to save diet plan: $e');
    }
  }

  void _showPatientInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Patient Health Profile'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Name', _healthProfile!.name),
              _buildInfoRow('Age', '${_healthProfile!.age} years'),
              _buildInfoRow('BMI', _healthProfile!.bmi.toStringAsFixed(1)),
              _buildInfoRow('Diet Type', _healthProfile!.dietType),
              _buildInfoRow('Cuisine', _healthProfile!.cuisinePreference),
              if (_healthProfile!.isPregnant) _buildInfoRow('Pregnant', 'Yes'),
              if (_healthProfile!.isBreastfeeding)
                _buildInfoRow('Breastfeeding', 'Yes'),
              if (_healthProfile!.hormonalDisorders.isNotEmpty)
                _buildInfoRow(
                    'Disorders', _healthProfile!.hormonalDisorders.join(', ')),
            ],
          ),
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

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
