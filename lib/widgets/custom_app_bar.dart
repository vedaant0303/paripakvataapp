import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/language_provider.dart';
import '../utils/app_colors.dart';
import '../screens/profile_screen.dart';
import 'translated_text.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? customTitle;
  final bool showBackButton;

  const CustomAppBar({
    super.key,
    this.customTitle,
    this.showBackButton = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(65);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            AppColors.sage.withOpacity(0.3),
            AppColors.softTeal.withOpacity(0.2),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.softTeal.withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              // Profile Picture
              if (showBackButton)
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppColors.deepTeal),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                )
              else
                _ProfilePicture(),

              const SizedBox(width: 8),

              // App Logo
              ClipOval(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.softTeal.withOpacity(0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // App Name
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TranslatedText(
                      customTitle ?? 'Paripakvata',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.deepTeal,
                        letterSpacing: 0.3,
                      ),
                    ),
                    if (customTitle == null)
                      TranslatedText(
                        'Women Health Companion',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ),

              // Language Selector
              _LanguageDropdown(),

              const SizedBox(width: 6),

              // Logout Button
              _LogoutButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: PopupMenuButton<String>(
        tooltip: 'Change Language',
        offset: const Offset(0, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white.withOpacity(0.9),
                AppColors.sage.withOpacity(0.4),
                AppColors.softTeal.withOpacity(0.3),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.deepTeal.withOpacity(0.3),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.softTeal.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.language,
                color: AppColors.deepTeal,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                languageProvider.locale.languageCode.toUpperCase(),
                style: const TextStyle(
                  color: AppColors.deepTeal,
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                ),
              ),
              const Icon(
                Icons.arrow_drop_down,
                color: AppColors.deepTeal,
                size: 16,
              ),
            ],
          ),
        ),
        onSelected: (String code) {
          languageProvider.setLocale(Locale(code));
        },
        itemBuilder: (context) {
          return LanguageProvider.supportedLanguages.map((lang) {
            final isSelected =
                languageProvider.locale.languageCode == lang['code'];
            return PopupMenuItem<String>(
              value: lang['code'],
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.sage.withOpacity(0.5)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.deepTeal,
                        size: 18,
                      ),
                    if (isSelected) const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lang['nativeName']!,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: isSelected
                                  ? AppColors.deepTeal
                                  : Colors.black87,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            lang['name']!,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList();
        },
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () async {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const TranslatedText(
                'Logout',
                style: TextStyle(
                  color: AppColors.deepTeal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: const TranslatedText('Are you sure you want to logout?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const TranslatedText('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.deepTeal,
                  ),
                  child: const TranslatedText('Logout'),
                ),
              ],
            ),
          );

          if (confirm == true) {
            await Supabase.instance.client.auth.signOut();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/role-selection',
                (route) => false,
              );
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: AppColors.coralGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppColors.coral.withOpacity(0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(
            Icons.logout,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
    );
  }
}

class _ProfilePicture extends StatefulWidget {
  @override
  State<_ProfilePicture> createState() => _ProfilePictureState();
}

class _ProfilePictureState extends State<_ProfilePicture> {
  String? _profilePictureUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfilePicture();
  }

  Future<void> _loadProfilePicture() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      print('🔍 DEBUG: Current user ID: ${user?.id}');

      if (user != null) {
        final response = await Supabase.instance.client
            .from('user_profiles')
            .select('profile_picture_url')
            .eq('user_id', user.id)
            .single();

        print(
            '🔍 DEBUG: Profile picture URL from DB: ${response['profile_picture_url']}');

        if (mounted) {
          setState(() {
            _profilePictureUrl = response['profile_picture_url'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('❌ DEBUG: Error loading profile picture: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        // Navigate to profile and reload picture when coming back
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
        // Reload picture after returning from profile screen
        _loadProfilePicture();
      },
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF4DB6AC),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4DB6AC).withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipOval(
          child: _isLoading
              ? Container(
                  color: Colors.white,
                  child: const Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : _profilePictureUrl != null
                  ? Image.network(
                      // Add timestamp to prevent caching issues
                      '$_profilePictureUrl?t=${DateTime.now().millisecondsSinceEpoch}',
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFF4DB6AC),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 24,
                          ),
                        );
                      },
                    )
                  : Container(
                      color: const Color(0xFF4DB6AC),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
        ),
      ),
    );
  }
}
