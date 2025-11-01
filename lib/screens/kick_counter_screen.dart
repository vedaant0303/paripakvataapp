import 'package:flutter/material.dart';
import 'dart:async';
import '../models/pregnancy_profile.dart';
import '../models/kick_count.dart';
import '../services/pregnancy_tracker_service.dart';

class KickCounterScreen extends StatefulWidget {
  final PregnancyProfile profile;

  const KickCounterScreen({super.key, required this.profile});

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  final PregnancyTrackerService _service = PregnancyTrackerService();
  KickCount? _todayKickCount;
  List<KickCount> _history = [];
  bool _isLoading = false;
  bool _is10KickTestActive = false;
  Timer? _testTimer;
  int _testElapsedMinutes = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _testTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final todayKickCount = await _service.getTodayKickCount(widget.profile.id);
    final history = await _service.getKickCountHistory(widget.profile.id);
    setState(() {
      _todayKickCount = todayKickCount;
      _history = history;
      _isLoading = false;
    });
  }

  void _incrementKick() async {
    if (_todayKickCount == null) return;

    final updated = await _service.incrementKickCount(
      _todayKickCount!.id,
      _todayKickCount!.kickCount,
    );

    if (updated != null) {
      setState(() => _todayKickCount = updated);

      // Check if 10-kick test completed
      if (_is10KickTestActive && updated.kickCount >= 10) {
        _complete10KickTest();
      }
    }
  }

  void _start10KickTest() {
    setState(() {
      _is10KickTestActive = true;
      _testElapsedMinutes = 0;
    });

    _testTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      setState(() => _testElapsedMinutes++);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            '10-Kick Test Started! Tap the button each time you feel movement.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _complete10KickTest() async {
    _testTimer?.cancel();

    await _service.complete10KickTest(
      _todayKickCount!.id,
      _testElapsedMinutes,
    );

    setState(() => _is10KickTestActive = false);

    _loadData();

    final message = _testElapsedMinutes <= 120
        ? '✅ Normal! You reached 10 kicks in $_testElapsedMinutes minutes.'
        : '⚠️ The test took longer than 2 hours ($_testElapsedMinutes min). Consider contacting your healthcare provider.';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('10-Kick Test Complete'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _cancel10KickTest() {
    _testTimer?.cancel();
    setState(() {
      _is10KickTestActive = false;
      _testElapsedMinutes = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final kickCount = _todayKickCount?.kickCount ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kick Counter'),
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Counter Card
                          Container(
                            padding: const EdgeInsets.all(32),
                            margin: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE91E63), Color(0xFFFF6B9D)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFFE91E63).withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                if (_is10KickTestActive) ...[
                                  const Text(
                                    '10-Kick Test Active',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    'Elapsed: $_testElapsedMinutes minutes',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                const Text(
                                  'Today\'s Kicks',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '$kickCount',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 96,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Tap Button
                                GestureDetector(
                                  onTap: _incrementKick,
                                  child: Container(
                                    width: 200,
                                    height: 200,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 20,
                                          offset: const Offset(0, 10),
                                        ),
                                      ],
                                    ),
                                    child: const Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.favorite,
                                          size: 64,
                                          color: Color(0xFFE91E63),
                                        ),
                                        SizedBox(height: 12),
                                        Text(
                                          'TAP',
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFE91E63),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                // Test Button
                                if (!_is10KickTestActive)
                                  OutlinedButton(
                                    onPressed: kickCount >= 10
                                        ? null
                                        : _start10KickTest,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                          color: Colors.white, width: 2),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 32,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Text('Start 10-Kick Test'),
                                  )
                                else
                                  OutlinedButton(
                                    onPressed: _cancel10KickTest,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.white,
                                      side: const BorderSide(
                                          color: Colors.white, width: 2),
                                    ),
                                    child: const Text('Cancel Test'),
                                  ),
                              ],
                            ),
                          ),

                          // Info Card
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(Icons.info,
                                            color: Color(0xFFE91E63)),
                                        SizedBox(width: 8),
                                        Text(
                                          'About Kick Counting',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '• Start counting after 28 weeks\n'
                                      '• Count kicks when baby is usually active\n'
                                      '• 10 kicks within 2 hours is normal\n'
                                      '• Contact doctor if patterns change significantly',
                                      style: TextStyle(
                                        fontSize: 14,
                                        height: 1.6,
                                        color: Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // History Header
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(
                              children: [
                                const Text(
                                  'History',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'Last 30 days',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),

                          // History List
                          _history.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.history,
                                        size: 64,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No kick history yet',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16),
                                  itemCount: _history.length,
                                  itemBuilder: (context, index) {
                                    final kickCount = _history[index];
                                    return Card(
                                      margin: const EdgeInsets.only(bottom: 8),
                                      child: ListTile(
                                        leading: CircleAvatar(
                                          backgroundColor:
                                              kickCount.kickCount >= 10
                                                  ? Colors.green
                                                  : Colors.orange,
                                          child: Text(
                                            '${kickCount.kickCount}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          kickCount.date
                                              .toIso8601String()
                                              .split('T')[0],
                                        ),
                                        subtitle: Text(kickCount.statusMessage),
                                        trailing: kickCount.tenKickTestComplete
                                            ? const Icon(Icons.check_circle,
                                                color: Colors.green)
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
