import 'package:flutter/material.dart';
import 'dart:async';
import '../models/pregnancy_profile.dart';
import '../models/contraction.dart';
import '../services/pregnancy_tracker_service.dart';
import 'package:intl/intl.dart';

class ContractionTimerScreen extends StatefulWidget {
  final PregnancyProfile profile;

  const ContractionTimerScreen({super.key, required this.profile});

  @override
  State<ContractionTimerScreen> createState() => _ContractionTimerScreenState();
}

class _ContractionTimerScreenState extends State<ContractionTimerScreen> {
  final PregnancyTrackerService _service = PregnancyTrackerService();
  List<Contraction> _contractions = [];
  Contraction? _currentContraction;
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isLoading = false;
  String _intensity = 'moderate';

  @override
  void initState() {
    super.initState();
    _loadContractions();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadContractions() async {
    setState(() => _isLoading = true);
    final contractions =
        await _service.getRecentContractions(widget.profile.id, hours: 24);
    setState(() {
      _contractions = contractions;
      _isLoading = false;
    });
  }

  void _startContraction() async {
    final contraction = await _service.startContraction(
      pregnancyId: widget.profile.id,
      intensity: _intensity,
    );

    if (contraction != null) {
      setState(() {
        _currentContraction = contraction;
        _elapsedSeconds = 0;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() => _elapsedSeconds++);
      });
    }
  }

  void _stopContraction() async {
    _timer?.cancel();

    if (_currentContraction != null) {
      await _service.endContraction(_currentContraction!.id);
      setState(() => _currentContraction = null);
      _loadContractions();
      _checkLaborPattern();
    }
  }

  Future<void> _checkLaborPattern() async {
    final analysis = await _service.analyzeContractions(widget.profile.id);

    if (analysis['isActiveLabor'] == true) {
      _showLaborAlert(analysis['message']);
    }
  }

  void _showLaborAlert(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 32),
            SizedBox(width: 8),
            Text('Labor Alert'),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Could add emergency contact feature here
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Call Doctor'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contraction Timer'),
        backgroundColor: const Color(0xFFFF4081),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: _contractions.isEmpty ? null : _showClearDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Timer Card
                Container(
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF4081), Color(0xFFFF6B9D)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF4081).withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        _currentContraction != null
                            ? 'Contraction in Progress'
                            : 'Ready to Track',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _formatDuration(_elapsedSeconds),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_currentContraction == null) ...[
                        const Text(
                          'Intensity:',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 8),
                        SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(
                              value: 'mild',
                              label: Text('Mild'),
                            ),
                            ButtonSegment(
                              value: 'moderate',
                              label: Text('Moderate'),
                            ),
                            ButtonSegment(
                              value: 'strong',
                              label: Text('Strong'),
                            ),
                          ],
                          selected: {_intensity},
                          onSelectionChanged: (Set<String> selection) {
                            setState(() => _intensity = selection.first);
                          },
                          style: ButtonStyle(
                            backgroundColor:
                                MaterialStateProperty.resolveWith((states) {
                              if (states.contains(MaterialState.selected)) {
                                return Colors.white;
                              }
                              return Colors.white.withOpacity(0.3);
                            }),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _currentContraction == null
                              ? _startContraction
                              : _stopContraction,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFFFF4081),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _currentContraction == null
                                    ? Icons.play_arrow
                                    : Icons.stop,
                                size: 28,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _currentContraction == null
                                    ? 'Start Contraction'
                                    : 'Stop Contraction',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Statistics
                if (_contractions.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildStatistics(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Contractions List
                Expanded(
                  child: _contractions.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.timer_off,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No contractions tracked yet',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _contractions.length,
                          itemBuilder: (context, index) {
                            final contraction = _contractions[index];
                            final previousContraction =
                                index < _contractions.length - 1
                                    ? _contractions[index + 1]
                                    : null;
                            final frequency = Contraction.calculateFrequency(
                              contraction,
                              previousContraction,
                            );

                            return _buildContractionCard(
                                contraction, frequency);
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatistics() {
    int totalDuration = 0;
    double totalFrequency = 0;
    int frequencyCount = 0;

    for (int i = 0; i < _contractions.length; i++) {
      if (_contractions[i].durationSeconds != null) {
        totalDuration += _contractions[i].durationSeconds!;
      }

      if (i < _contractions.length - 1) {
        final frequency = Contraction.calculateFrequency(
          _contractions[i],
          _contractions[i + 1],
        );
        if (frequency != null) {
          totalFrequency += frequency;
          frequencyCount++;
        }
      }
    }

    final avgDuration =
        _contractions.isNotEmpty ? totalDuration / _contractions.length : 0;
    final avgFrequency =
        frequencyCount > 0 ? totalFrequency / frequencyCount : 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem(
              'Count (24h)',
              _contractions.length.toString(),
              Icons.assessment,
            ),
            _buildStatItem(
              'Avg Duration',
              '${avgDuration.round()}s',
              Icons.timer,
            ),
            _buildStatItem(
              'Avg Frequency',
              '${avgFrequency.round()}m',
              Icons.av_timer,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFFFF4081)),
        const SizedBox(height: 4),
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

  Widget _buildContractionCard(Contraction contraction, double? frequency) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getIntensityColor(contraction.intensity),
          child: const Icon(Icons.waves, color: Colors.white),
        ),
        title: Row(
          children: [
            Text(
              DateFormat('h:mm a').format(contraction.startTime),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            if (contraction.intensity != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getIntensityColor(contraction.intensity)
                      .withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  contraction.intensity!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: _getIntensityColor(contraction.intensity),
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          'Duration: ${contraction.durationFormatted}${frequency != null ? " • Frequency: ${frequency.round()} min" : ""}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteContraction(contraction.id),
        ),
      ),
    );
  }

  Color _getIntensityColor(String? intensity) {
    switch (intensity) {
      case 'mild':
        return Colors.orange;
      case 'moderate':
        return Colors.deepOrange;
      case 'strong':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _deleteContraction(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Contraction'),
        content:
            const Text('Are you sure you want to delete this contraction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _service.deleteContraction(id);
      _loadContractions();
    }
  }

  void _showClearDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Contractions'),
        content: const Text(
            'Delete all tracked contractions from the last 24 hours?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      for (var contraction in _contractions) {
        await _service.deleteContraction(contraction.id);
      }
      _loadContractions();
    }
  }
}
