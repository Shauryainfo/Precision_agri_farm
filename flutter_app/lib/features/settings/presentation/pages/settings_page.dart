import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import '../../../../core/services/auth_service.dart';
import '../widgets/language_switcher_widget.dart';
import '../widgets/theme_switcher_widget.dart';
import '../../../../core/utils/localization_helper.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthService _authService = AuthService();
  Map<String, dynamic>? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _authService.getCurrentUser();
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _logout() async {
    try {
      await _authService.logout();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n?.errorLoggingOut ?? 'Error logging out'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      appBar: AppBar(
                 title: Text(l10n?.settings ?? 'Settings'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Profile Section
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Profile',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: const Color(0xFF2E7D32),
                                child: Text(
                                  _currentUser?['name']
                                          ?.substring(0, 1)
                                          .toUpperCase() ??
                                      'U',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _currentUser?['name'] ?? 'User',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      _currentUser?['email'] ??
                                          'user@example.com',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey,
                                      ),
                                    ),
                                    Text(
                                      _currentUser?['role'] ?? 'USER',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: const Color(0xFF2E7D32),
                                        fontWeight: FontWeight.w500,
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
                  ),
                  const SizedBox(height: 16),

                  // Settings Options
                  Card(
                    child: Column(
                      children: [
                        _buildSettingsTile(
                          icon: Icons.person,
                                                     title: l10n?.profile ?? 'Profile',
                                                     subtitle: l10n?.editProfileComingSoon ?? 'Edit profile coming soon',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                                                 content: Text(l10n?.editProfileComingSoon ?? 'Edit profile coming soon'),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _buildSettingsTile(
                          icon: Icons.notifications,
                                                     title: l10n?.notificationSettings ?? 'Notification Settings',
                                                     subtitle: l10n?.notificationSettingsComingSoon ?? 'Notification settings coming soon',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                                                 content: Text(l10n?.notificationSettingsComingSoon ?? 'Notification settings coming soon'),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _buildSettingsTile(
                          icon: Icons.security,
                                                     title: l10n?.securitySettings ?? 'Security Settings',
                                                     subtitle: l10n?.securitySettingsComingSoon ?? 'Security settings coming soon',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                                                 content: Text(l10n?.securitySettingsComingSoonDialog ?? 'Security settings coming soon'),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        // Language Switcher Widget
                        const LanguageSwitcherWidget(),
                        const Divider(height: 1),
                        // Theme Switcher Widget
                        const ThemeSwitcherWidget(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // App Information
                  Card(
                    child: Column(
                      children: [
                        _buildSettingsTile(
                          icon: Icons.help,
                                                     title: l10n?.helpSupport ?? 'Help & Support',
                                                     subtitle: l10n?.helpSupportComingSoon ?? 'Help & support coming soon',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                                                 content: Text(l10n?.helpSupportComingSoonDialog ?? 'Help & support coming soon'),
                              ),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _buildSettingsTile(
                          icon: Icons.info,
                                                     title: l10n?.aboutAgriSmart ?? 'About AgriSmart',
                                                     subtitle: l10n?.version ?? 'Version 1.0.0',
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                                                 title: Text(l10n?.aboutAgriSmart ?? 'About AgriSmart'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                                                         Text(l10n?.version ?? 'Version 1.0.0'),
                                    const SizedBox(height: 8),
                                    Text(
                                                                             l10n?.appTitle ?? 'AgriSmart',
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      '© 2024 AgriSmart. All rights reserved.',
                                    ),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                                                         child: Text(l10n?.ok ?? 'OK'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                                                         title: Text(l10n?.logout ?? 'Logout'),
                                                         content: Text(l10n?.logoutConfirmation ?? 'Are you sure you want to logout?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                                                 child: Text(l10n?.cancel ?? 'Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _logout();
                                },
                                                                 style: ElevatedButton.styleFrom(
                                   backgroundColor: Colors.red,
                                   foregroundColor: Colors.white,
                                 ),
                                 child: Text(l10n?.logout ?? 'Logout'),
                              ),
                            ],
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                                             child: Text(l10n?.logout ?? 'Logout'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF2E7D32)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }
}
