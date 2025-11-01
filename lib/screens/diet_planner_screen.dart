import 'package:flutter/material.dart';
import '../models/health_profile.dart';
import '../models/diet_plan.dart';
import '../services/diet_planner_service.dart';
import '../widgets/translated_text.dart';

class DietPlannerScreen extends StatefulWidget {
  const DietPlannerScreen({super.key});

  @override
  State<DietPlannerScreen> createState() => _DietPlannerScreenState();
}

class _DietPlannerScreenState extends State<DietPlannerScreen> {
  final DietPlannerService _service = DietPlannerService();
  HealthProfile? _currentProfile;
  DietPlan? _activePlan;
  bool _isLoading = false;
  int _selectedDay = 1;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final profile = await _service.getCurrentProfile();
      final plan = await _service.getActiveDietPlan();

      setState(() {
        _currentProfile = profile;
        _activePlan = plan;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to load data: $e');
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
        title: const TranslatedText('Diet Planner'),
        backgroundColor: const Color(0xFF667EEA),
        foregroundColor: Colors.white,
        actions: [
          if (_currentProfile != null)
            IconButton(
              icon: const Icon(Icons.info_outline),
              onPressed: () => _showProfileInfo(),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    // No profile or expired - show create profile
    if (_currentProfile == null || _currentProfile!.isExpired) {
      return _buildNoProfileView();
    }

    // Profile exists but no diet plan
    if (_activePlan == null) {
      return _buildNoDietPlanView();
    }

    // Show active diet plan
    return _buildDietPlanView();
  }

  Widget _buildNoProfileView() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.restaurant_menu,
                size: 80,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Create Your Health Profile',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _currentProfile?.isExpired == true
                  ? 'Your profile has expired. Create a new one to get a fresh diet plan.'
                  : 'Get a personalized 15-day diet plan tailored to your health needs.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _showHealthProfileDialog(),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Create Profile'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoDietPlanView() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.food_bank,
              size: 80,
              color: Colors.green,
            ),
            const SizedBox(height: 24),
            const Text(
              'Generate Your Diet Plan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Profile expires in ${_currentProfile!.daysRemaining} days',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => _generateDietPlan(),
              icon: const Icon(Icons.auto_awesome, color: Colors.white),
              label: const Text('Generate AI Diet Plan'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDietPlanView() {
    return Column(
      children: [
        // Profile & Plan Info Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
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
                          _activePlan!.planName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Profile expires in ${_currentProfile!.daysRemaining} days',
                          style: const TextStyle(
                            fontSize: 12,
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
                          '${_activePlan!.totalCalories}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const Text(
                          'kcal/day',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildMacroChip(
                      'P: ${_activePlan!.proteinG}g', Colors.orange),
                  const SizedBox(width: 8),
                  _buildMacroChip('C: ${_activePlan!.carbsG}g', Colors.blue),
                  const SizedBox(width: 8),
                  _buildMacroChip('F: ${_activePlan!.fatsG}g', Colors.yellow),
                ],
              ),
            ],
          ),
        ),

        // Day selector
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemCount: _activePlan!.durationDays,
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

        // Meals for selected day
        Expanded(
          child: _buildMealsList(),
        ),

        // New Profile Button
        Padding(
          padding: const EdgeInsets.all(16),
          child: OutlinedButton.icon(
            onPressed: () => _confirmNewProfile(),
            icon: const Icon(Icons.refresh),
            label: const Text('Create New Profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.green,
              side: const BorderSide(color: Colors.green),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMacroChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildMealsList() {
    final meals = _service.getMealsForDay(_activePlan!, _selectedDay);

    if (meals.isEmpty) {
      return const Center(
        child: Text('No meals found for this day'),
      );
    }

    // Group meals by meal type
    final Map<String, List<Map<String, dynamic>>> groupedMeals = {};
    for (var meal in meals) {
      final mealType = meal['meal_type'];
      if (!groupedMeals.containsKey(mealType)) {
        groupedMeals[mealType] = [];
      }
      groupedMeals[mealType]!.add(meal);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: groupedMeals.length,
      itemBuilder: (context, index) {
        final mealType = groupedMeals.keys.elementAt(index);
        final mealItems = groupedMeals[mealType]!;

        return _buildMealCard(mealType, mealItems);
      },
    );
  }

  Widget _buildMealCard(String mealType, List<Map<String, dynamic>> items) {
    // Calculate total calories for this meal
    final totalCals =
        items.fold<int>(0, (sum, item) => sum + (item['calories'] as int));

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getMealColor(mealType).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getMealIcon(mealType),
            color: _getMealColor(mealType),
          ),
        ),
        title: Text(
          mealType,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          '$totalCals kcal',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 13,
          ),
        ),
        children: items
            .map((item) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item['food'],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${item['calories']} kcal',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['quantity'],
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _buildNutrientBadge(
                                'P: ${item['protein']}g', Colors.orange),
                            const SizedBox(width: 6),
                            _buildNutrientBadge(
                                'C: ${item['carbs']}g', Colors.blue),
                            const SizedBox(width: 6),
                            _buildNutrientBadge(
                                'F: ${item['fats']}g', Colors.amber),
                          ],
                        ),
                      ],
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildNutrientBadge(String text, Color color) {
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

  void _showProfileInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Health Profile'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildInfoRow('Name', _currentProfile!.name),
              _buildInfoRow('Age', '${_currentProfile!.age} years'),
              _buildInfoRow('Height', '${_currentProfile!.heightCm} cm'),
              _buildInfoRow('Weight', '${_currentProfile!.weightKg} kg'),
              _buildInfoRow('BMI', _currentProfile!.bmi.toStringAsFixed(1)),
              _buildInfoRow('Menstrual Cycle',
                  _currentProfile!.menstrualCycleStatus.toUpperCase()),
              const Divider(),
              _buildInfoRow('Diet Type',
                  _currentProfile!.dietType.replaceAll('_', ' ').toUpperCase()),
              _buildInfoRow(
                  'Cuisine', _currentProfile!.cuisinePreference.toUpperCase()),
              const Divider(),
              if (_currentProfile!.isPregnant) _buildInfoRow('Pregnant', 'Yes'),
              if (_currentProfile!.isBreastfeeding)
                _buildInfoRow('Breastfeeding', 'Yes'),
              if (_currentProfile!.hormonalDisorders.isNotEmpty)
                _buildInfoRow('Hormonal Disorders',
                    _currentProfile!.hormonalDisorders.join(', ')),
              const Divider(),
              _buildInfoRow(
                  'Expires in', '${_currentProfile!.daysRemaining} days'),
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
            width: 120,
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

  void _confirmNewProfile() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Profile?'),
        content: const Text(
          'Creating a new profile will replace your current diet plan. '
          'This action cannot be undone. Continue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showHealthProfileDialog();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Create New'),
          ),
        ],
      ),
    );
  }

  void _showHealthProfileDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HealthProfileFormScreen(
          onProfileCreated: (profile) async {
            setState(() => _isLoading = true);
            try {
              // Delete old profile if exists
              if (_currentProfile != null) {
                await _service.deleteProfile(_currentProfile!.id!);
              }

              // Create new profile
              final newProfile = await _service.createProfile(profile);

              // Generate diet plan
              final dietPlan =
                  await _service.generateAndSaveDietPlan(newProfile);

              setState(() {
                _currentProfile = newProfile;
                _activePlan = dietPlan;
                _isLoading = false;
              });

              _showSuccess('Diet plan generated successfully!');
            } catch (e) {
              setState(() => _isLoading = false);
              _showError('Failed to generate diet plan: $e');
            }
          },
        ),
      ),
    );
  }

  Future<void> _generateDietPlan() async {
    if (_currentProfile == null) return;

    setState(() => _isLoading = true);
    try {
      final dietPlan = await _service.generateAndSaveDietPlan(_currentProfile!);

      setState(() {
        _activePlan = dietPlan;
        _isLoading = false;
      });

      _showSuccess('Diet plan generated successfully!');
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Failed to generate diet plan: $e');
    }
  }
}

// Health Profile Form Screen
class HealthProfileFormScreen extends StatefulWidget {
  final Function(HealthProfile) onProfileCreated;

  const HealthProfileFormScreen({
    super.key,
    required this.onProfileCreated,
  });

  @override
  State<HealthProfileFormScreen> createState() =>
      _HealthProfileFormScreenState();
}

class _HealthProfileFormScreenState extends State<HealthProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String _menstrualCycle = 'regular';
  bool _isPregnant = false;
  bool _isBreastfeeding = false;
  final List<String> _selectedDisorders = [];
  String _dietType = 'vegetarian';
  String _cuisinePreference = 'indian';

  final List<String> _availableDisorders = [
    'PCOS',
    'PCOD',
    'Thyroid',
    'Diabetes',
    'Endometriosis',
    'Other'
  ];

  final Map<String, String> _dietTypes = {
    'vegetarian': '🌱 Vegetarian',
    'non_vegetarian': '🍗 Non-Vegetarian',
    'vegan': '🥗 Vegan',
    'eggetarian': '🥚 Eggetarian',
  };

  final Map<String, String> _cuisineTypes = {
    'indian': '🇮🇳 Indian',
    'italian': '🇮🇹 Italian',
    'chinese': '🇨🇳 Chinese',
    'mexican': '🇲🇽 Mexican',
    'mediterranean': '🌊 Mediterranean',
    'continental': '🍽️ Continental',
    'asian': '🍜 Asian',
    'mixed': '🌍 Mixed/International',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Profile'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Personal Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
              validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ageController,
              decoration: const InputDecoration(
                labelText: 'Age',
                prefixIcon: Icon(Icons.cake),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v?.isEmpty ?? true) return 'Required';
                final age = int.tryParse(v!);
                if (age == null || age < 10 || age > 100) {
                  return 'Enter valid age (10-100)';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _heightController,
                    decoration: const InputDecoration(
                      labelText: 'Height (cm)',
                      prefixIcon: Icon(Icons.height),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'Required';
                      final h = double.tryParse(v!);
                      if (h == null || h < 100 || h > 250) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _weightController,
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      prefixIcon: Icon(Icons.monitor_weight),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v?.isEmpty ?? true) return 'Required';
                      final w = double.tryParse(v!);
                      if (w == null || w < 30 || w > 200) {
                        return 'Invalid';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Dietary Preferences',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _dietType,
              decoration: const InputDecoration(
                labelText: 'Diet Type',
                prefixIcon: Icon(Icons.restaurant),
                border: OutlineInputBorder(),
                helperText: 'Choose your dietary preference',
              ),
              items: _dietTypes.entries
                  .map((entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _dietType = v!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _cuisinePreference,
              decoration: const InputDecoration(
                labelText: 'Cuisine Preference',
                prefixIcon: Icon(Icons.public),
                border: OutlineInputBorder(),
                helperText: 'Your preferred cuisine style',
              ),
              items: _cuisineTypes.entries
                  .map((entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _cuisinePreference = v!),
            ),
            const SizedBox(height: 24),
            const Text(
              'Health Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _menstrualCycle,
              decoration: const InputDecoration(
                labelText: 'Menstrual Cycle',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'regular', child: Text('Regular')),
                DropdownMenuItem(value: 'irregular', child: Text('Irregular')),
              ],
              onChanged: (v) => setState(() => _menstrualCycle = v!),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Currently Pregnant'),
              value: _isPregnant,
              onChanged: (v) => setState(() => _isPregnant = v),
              activeColor: Colors.green,
            ),
            SwitchListTile(
              title: const Text('Currently Breastfeeding'),
              value: _isBreastfeeding,
              onChanged: (v) => setState(() => _isBreastfeeding = v),
              activeColor: Colors.green,
            ),
            const SizedBox(height: 16),
            const Text(
              'Hormonal Disorders (if any)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: _availableDisorders
                  .map((disorder) => FilterChip(
                        label: Text(disorder),
                        selected: _selectedDisorders.contains(disorder),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedDisorders.add(disorder);
                            } else {
                              _selectedDisorders.remove(disorder);
                            }
                          });
                        },
                        selectedColor: Colors.green.withOpacity(0.3),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Generate Diet Plan',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final height = double.parse(_heightController.text);
    final weight = double.parse(_weightController.text);
    final bmi = HealthProfile.calculateBMI(height, weight);

    final profile = HealthProfile(
      userId: '',
      name: _nameController.text,
      age: int.parse(_ageController.text),
      heightCm: height,
      weightKg: weight,
      bmi: bmi,
      menstrualCycleStatus: _menstrualCycle,
      isPregnant: _isPregnant,
      isBreastfeeding: _isBreastfeeding,
      hormonalDisorders: _selectedDisorders,
      dietType: _dietType,
      cuisinePreference: _cuisinePreference,
    );

    Navigator.pop(context);
    widget.onProfileCreated(profile);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }
}
