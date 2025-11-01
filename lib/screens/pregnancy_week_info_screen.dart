import 'package:flutter/material.dart';
import '../models/pregnancy_profile.dart';
import '../models/weekly_development_info.dart';

class PregnancyWeekInfoScreen extends StatefulWidget {
  final PregnancyProfile profile;

  const PregnancyWeekInfoScreen({super.key, required this.profile});

  @override
  State<PregnancyWeekInfoScreen> createState() =>
      _PregnancyWeekInfoScreenState();
}

class _PregnancyWeekInfoScreenState extends State<PregnancyWeekInfoScreen> {
  late int _selectedWeek;

  @override
  void initState() {
    super.initState();
    _selectedWeek = widget.profile.currentWeek;
  }

  @override
  Widget build(BuildContext context) {
    final weekInfo = WeeklyDevelopmentInfo.getInfoForWeek(_selectedWeek);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Week by Week'),
        backgroundColor: const Color(0xFFFF6B9D),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Week Selector
          Container(
            height: 80,
            color: Colors.grey[100],
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              itemCount: 42,
              itemBuilder: (context, index) {
                final week = index + 1;
                final isCurrentWeek = week == widget.profile.currentWeek;
                final isSelected = week == _selectedWeek;

                return GestureDetector(
                  onTap: () => setState(() => _selectedWeek = week),
                  child: Container(
                    width: 56,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFFFF6B9D)
                          : isCurrentWeek
                              ? const Color(0xFFFF6B9D).withOpacity(0.3)
                              : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isCurrentWeek
                            ? const Color(0xFFFF6B9D)
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$week',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isSelected ? Colors.white : Colors.black87,
                          ),
                        ),
                        Text(
                          'wk',
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected ? Colors.white : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Week Details
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Week $_selectedWeek',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFF6B9D),
                          ),
                        ),
                        Text(
                          weekInfo.trimester,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Baby Size Comparison
                  _buildSectionCard(
                    'Baby Size',
                    Icons.apple,
                    [
                      _buildInfoTile('Size comparison', weekInfo.babySize),
                      _buildInfoTile('Length', weekInfo.babyLength),
                      _buildInfoTile('Weight', weekInfo.babyWeight),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Fetal Development
                  _buildSectionCard(
                    'Fetal Development',
                    Icons.child_care,
                    [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          weekInfo.fetalDevelopment,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Mother's Changes
                  _buildSectionCard(
                    'Your Body',
                    Icons.pregnant_woman,
                    [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          weekInfo.motherChanges,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tips
                  _buildSectionCard(
                    'Tips & Recommendations',
                    Icons.lightbulb,
                    weekInfo.tips
                        .map((tip) => ListTile(
                              leading: const Icon(
                                Icons.check_circle,
                                color: Color(0xFFFF6B9D),
                              ),
                              title: Text(tip),
                              dense: true,
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, color: const Color(0xFFFF6B9D)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
