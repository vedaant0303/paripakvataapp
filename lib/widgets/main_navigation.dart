import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_colors.dart';
import '../providers/language_provider.dart';
import '../screens/diet_planner_screen.dart';
import '../screens/chat_screen.dart';
import '../screens/mental_health_dashboard_screen.dart';
import '../screens/scan_report_screen.dart';

class MainNavigation extends StatefulWidget {
  final Widget homeScreen;

  const MainNavigation({
    super.key,
    required this.homeScreen,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  List<Widget> _buildScreens() {
    return [
      widget.homeScreen, // Home/Dashboard
      const ScanReportScreen(), // Reports
      const DietPlannerScreen(), // Diet Plan
      const ChatScreen(), // AI Assistant
      const MentalHealthDashboardScreen(), // Wellbeing
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Listen to language changes to rebuild screens
    final languageProvider = context.watch<LanguageProvider>();

    return Scaffold(
      body: IndexedStack(
        key: ValueKey(languageProvider
            .locale.languageCode), // Force rebuild when language changes
        index: _selectedIndex,
        children: _buildScreens(),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA), // Off-white color
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
            child: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: _onItemTapped,
              type: BottomNavigationBarType.fixed,
              backgroundColor: const Color(0xFFFAFAFA), // Off-white color
              selectedItemColor: AppColors.deepTeal,
              unselectedItemColor: Colors.grey.shade400,
              selectedFontSize: 11,
              unselectedFontSize: 10,
              elevation: 0,
              selectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
                height: 1.2,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
              items: [
                _buildNavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.article_rounded,
                  label: 'Reports',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.restaurant_menu_rounded,
                  label: 'Diet Plan',
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.smart_toy_rounded,
                  label: 'AI Assistant',
                  index: 3,
                ),
                _buildNavItem(
                  icon: Icons.favorite_rounded,
                  label: 'Wellbeing',
                  index: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = _selectedIndex == index;

    return BottomNavigationBarItem(
      icon: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected
              ? LinearGradient(
                  colors: [
                    AppColors.softTeal.withOpacity(0.2),
                    AppColors.sage.withOpacity(0.15),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 24,
        ),
      ),
      label: label,
      tooltip: '', // Disable default tooltip since we're handling translation
    );
  }
}
