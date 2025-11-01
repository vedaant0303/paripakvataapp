import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/exercise_wellness_service.dart';
import '../models/hydration_log.dart';

class HydrationTrackerScreen extends StatefulWidget {
  const HydrationTrackerScreen({super.key});

  @override
  State<HydrationTrackerScreen> createState() => _HydrationTrackerScreenState();
}

class _HydrationTrackerScreenState extends State<HydrationTrackerScreen> {
  final _service = ExerciseWellnessService();
  bool _isLoading = true;
  List<HydrationLog> _todayLogs = [];
  Map<String, dynamic> _progress = {};

  final List<Map<String, dynamic>> _quickAmounts = [
    {'label': 'Glass', 'ml': 250, 'icon': Icons.local_drink},
    {'label': 'Bottle', 'ml': 500, 'icon': Icons.water_drop},
    {'label': 'Large', 'ml': 1000, 'icon': Icons.sports_bar},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final logs = await _service.getHydrationLogs();
      final progress = await _service.getHydrationProgress();

      setState(() {
        _todayLogs = logs;
        _progress = progress;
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

  Future<void> _logWater(int amountMl) async {
    try {
      await _service.logWater(amountMl);
      await _loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Logged ${amountMl}ml of water'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error logging water: $e')),
        );
      }
    }
  }

  Future<void> _deleteLog(String logId) async {
    try {
      await _service.deleteHydrationLog(logId);
      await _loadData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Log deleted')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting log: $e')),
        );
      }
    }
  }

  void _showCustomAmountDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Log Water'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount (ml)',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final amount = int.tryParse(controller.text);
                if (amount != null && amount > 0) {
                  Navigator.pop(context);
                  _logWater(amount);
                }
              },
              child: const Text('Log'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentMl = _progress['currentMl'] ?? 0;
    final goalMl = _progress['goalMl'] ?? 2000;
    final progress = (_progress['progress'] ?? 0.0).clamp(0.0, 1.0);
    final goalMet = _progress['goalMet'] ?? false;
    final remainingMl = _progress['remainingMl'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hydration Tracker'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProgressCard(
                        currentMl, goalMl, progress, goalMet, remainingMl),
                    const SizedBox(height: 20),
                    _buildQuickLogButtons(),
                    const SizedBox(height: 20),
                    _buildTodayLogs(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildProgressCard(int currentMl, int goalMl, double progress,
      bool goalMet, int remainingMl) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 150,
                  width: 150,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      goalMet ? Colors.green : Colors.blue,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Icon(
                      goalMet ? Icons.check_circle : Icons.water_drop,
                      size: 40,
                      color: goalMet ? Colors.green : Colors.blue,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${(currentMl / 1000).toStringAsFixed(1)}L',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'of ${(goalMl / 1000).toStringAsFixed(1)}L',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (goalMet)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.celebration, color: Colors.green[700], size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Daily goal achieved!',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            else
              Text(
                '${(remainingMl / 1000).toStringAsFixed(1)}L remaining',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickLogButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Log',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            ..._quickAmounts.map((amount) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: _buildQuickLogButton(
                    label: amount['label'] as String,
                    ml: amount['ml'] as int,
                    icon: amount['icon'] as IconData,
                  ),
                ),
              );
            }),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: _buildQuickLogButton(
                  label: 'Custom',
                  ml: 0,
                  icon: Icons.edit,
                  onTap: _showCustomAmountDialog,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickLogButton({
    required String label,
    required int ml,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap ?? () => _logWater(ml),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            children: [
              Icon(icon, size: 32, color: Colors.blue[400]),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              if (ml > 0)
                Text(
                  '${ml}ml',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTodayLogs() {
    if (_todayLogs.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Center(
            child: Column(
              children: [
                Icon(Icons.water_drop_outlined,
                    size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No water logged today',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Today\'s Logs',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${_todayLogs.length} entries',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _todayLogs.length,
          itemBuilder: (context, index) {
            final log = _todayLogs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue[100],
                  child: Icon(Icons.water_drop, color: Colors.blue[700]),
                ),
                title: Text('${log.amountMl}ml'),
                subtitle: Text(log.logTime),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Log'),
                        content: const Text(
                            'Are you sure you want to delete this entry?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              _deleteLog(log.id);
                            },
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
