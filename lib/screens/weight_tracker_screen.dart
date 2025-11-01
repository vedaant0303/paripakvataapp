import 'package:flutter/material.dart';
import '../models/pregnancy_profile.dart';
import '../models/weight_tracking.dart';
import '../services/pregnancy_tracker_service.dart';
import 'package:fl_chart/fl_chart.dart';

class WeightTrackerScreen extends StatefulWidget {
  final PregnancyProfile profile;

  const WeightTrackerScreen({super.key, required this.profile});

  @override
  State<WeightTrackerScreen> createState() => _WeightTrackerScreenState();
}

class _WeightTrackerScreenState extends State<WeightTrackerScreen> {
  final PregnancyTrackerService _service = PregnancyTrackerService();
  List<WeightTracking> _weightHistory = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadWeightHistory();
  }

  Future<void> _loadWeightHistory() async {
    setState(() => _isLoading = true);
    final history = await _service.getWeightHistory(widget.profile.id);
    setState(() {
      _weightHistory = history;
      _isLoading = false;
    });
  }

  double get _currentWeight {
    return _weightHistory.isEmpty
        ? (widget.profile.prePregnancyWeight ?? 0)
        : _weightHistory.last.weight;
  }

  double get _weightGain {
    if (widget.profile.prePregnancyWeight == null) return 0;
    return _currentWeight - widget.profile.prePregnancyWeight!;
  }

  @override
  Widget build(BuildContext context) {
    final hasPrePregnancyData = widget.profile.prePregnancyWeight != null &&
        widget.profile.prePregnancyBmi != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weight Tracker'),
        backgroundColor: const Color(0xFFFFC0CB),
        foregroundColor: Colors.black87,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current Stats Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text(
                            'Current Weight',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${_currentWeight.toStringAsFixed(1)} kg',
                            style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFFFC0CB),
                            ),
                          ),
                          if (hasPrePregnancyData) ...[
                            const Divider(height: 32),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatColumn(
                                  'Pre-Pregnancy',
                                  '${widget.profile.prePregnancyWeight!.toStringAsFixed(1)} kg',
                                ),
                                _buildStatColumn(
                                  'Weight Gain',
                                  '${_weightGain >= 0 ? "+" : ""}${_weightGain.toStringAsFixed(1)} kg',
                                ),
                                _buildStatColumn(
                                  'Week',
                                  '${widget.profile.currentWeek}',
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Weight Gain Status
                  if (hasPrePregnancyData && _weightHistory.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.assessment,
                                    color: Color(0xFFFFC0CB)),
                                SizedBox(width: 8),
                                Text(
                                  'Weight Gain Status',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _weightHistory.last.getWeightGainStatus(
                                widget.profile.prePregnancyBmi!,
                                widget.profile.prePregnancyWeight!,
                              ),
                              style: TextStyle(
                                fontSize: 15,
                                color: _getStatusColor(
                                    _weightHistory.last.getWeightGainStatus(
                                  widget.profile.prePregnancyBmi!,
                                  widget.profile.prePregnancyWeight!,
                                )),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _getWeightGainAdvice(),
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Chart
                  if (_weightHistory.length >= 2) ...[
                    const Text(
                      'Weight Progress',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          height: 250,
                          child: _buildChart(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // History
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Weight History',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      TextButton.icon(
                        onPressed: _showAddWeightDialog,
                        icon: const Icon(Icons.add),
                        label: const Text('Log Weight'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  _weightHistory.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.monitor_weight,
                                  size: 64,
                                  color: Colors.grey[400],
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No weight entries yet',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: _showAddWeightDialog,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFFC0CB),
                                  ),
                                  child: const Text('Log First Weight'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _weightHistory.length,
                          itemBuilder: (context, index) {
                            final entry =
                                _weightHistory.reversed.toList()[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFFFFC0CB),
                                  child: Text(
                                    'W${entry.weekNumber}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  '${entry.weight.toStringAsFixed(1)} kg',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: hasPrePregnancyData
                                    ? Text(
                                        'Gain: ${entry.weightGainFrom(widget.profile.prePregnancyWeight!).toStringAsFixed(1)} kg • ${entry.recordedAt.toIso8601String().split('T')[0]}')
                                    : Text(entry.recordedAt
                                        .toIso8601String()
                                        .split('T')[0]),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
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

  Widget _buildChart() {
    final spots = _weightHistory.asMap().entries.map((entry) {
      return FlSpot(
        entry.value.weekNumber.toDouble(),
        entry.value.weight,
      );
    }).toList();

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => Text(
                '${value.toInt()}',
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => Text(
                'W${value.toInt()}',
                style: const TextStyle(fontSize: 10),
              ),
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFFFFC0CB),
            barWidth: 3,
            dotData: const FlDotData(show: true),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFFFFC0CB).withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    if (status.contains('Within')) return Colors.green;
    if (status.contains('Above')) return Colors.orange;
    return Colors.red;
  }

  String _getWeightGainAdvice() {
    if (widget.profile.prePregnancyBmi == null) return '';

    final bmi = widget.profile.prePregnancyBmi!;
    if (bmi < 18.5) {
      return 'Recommended total gain: 12.5-18 kg (28-40 lbs)';
    } else if (bmi < 25) {
      return 'Recommended total gain: 11.5-16 kg (25-35 lbs)';
    } else if (bmi < 30) {
      return 'Recommended total gain: 7-11.5 kg (15-25 lbs)';
    } else {
      return 'Recommended total gain: 5-9 kg (11-20 lbs)';
    }
  }

  void _showAddWeightDialog() {
    final weightController = TextEditingController();
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Weight'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: weightController,
              decoration: const InputDecoration(
                labelText: 'Weight (kg)',
                prefixIcon: Icon(Icons.monitor_weight),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              autofocus: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.note),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final weight = double.tryParse(weightController.text);
              if (weight == null || weight <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid weight')),
                );
                return;
              }

              await _service.logWeight(
                pregnancyId: widget.profile.id,
                weekNumber: widget.profile.currentWeek,
                weight: weight,
                notes:
                    notesController.text.isEmpty ? null : notesController.text,
              );

              Navigator.pop(context);
              _loadWeightHistory();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Weight logged successfully'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFC0CB),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
