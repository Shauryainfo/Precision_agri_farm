import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';

class AdminProfilePage extends StatefulWidget {
  const AdminProfilePage({super.key});

  @override
  State<AdminProfilePage> createState() => _AdminProfilePageState();
}

class _AdminProfilePageState extends State<AdminProfilePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Profile Data
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _organizationController = TextEditingController();
  final TextEditingController _positionController = TextEditingController();
  
  // App Preferences
  bool _isNotificationsEnabled = true;
  bool _isDataSyncEnabled = true;
  bool _isPrivacyModeEnabled = false;
  String _selectedLanguage = 'English';
  
  // Notification Settings
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _smsNotifications = false;
  bool _weeklyReports = true;
  bool _dailyAlerts = true;
  bool _systemUpdates = true;
  
  // Privacy Settings
  bool _shareAnalytics = true;
  bool _shareUsageData = false;
  bool _allowLocationAccess = true;
  bool _showOnlineStatus = true;
  
  // Data Sync Settings
  bool _autoSync = true;
  bool _syncOnWifiOnly = true;
  bool _backupData = true;
  int _syncInterval = 30; // minutes
  
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          setState(() {
            _nameController.text = data['name'] ?? '';
            _emailController.text = data['email'] ?? '';
            _phoneController.text = data['phone'] ?? '';
            _organizationController.text = data['organization'] ?? '';
            _positionController.text = data['position'] ?? '';
            
            // Load preferences (excluding theme settings which are handled by ThemeProvider)
            _isNotificationsEnabled = data['preferences']?['notifications'] ?? true;
            _isDataSyncEnabled = data['preferences']?['dataSync'] ?? true;
            _isPrivacyModeEnabled = data['preferences']?['privacyMode'] ?? false;
            _selectedLanguage = data['preferences']?['language'] ?? 'English';
            
            // Load notification settings
            _emailNotifications = data['notifications']?['email'] ?? true;
            _pushNotifications = data['notifications']?['push'] ?? true;
            _smsNotifications = data['notifications']?['sms'] ?? false;
            _weeklyReports = data['notifications']?['weeklyReports'] ?? true;
            _dailyAlerts = data['notifications']?['dailyAlerts'] ?? true;
            _systemUpdates = data['notifications']?['systemUpdates'] ?? true;
            
            // Load privacy settings
            _shareAnalytics = data['privacy']?['shareAnalytics'] ?? true;
            _shareUsageData = data['privacy']?['shareUsageData'] ?? false;
            _allowLocationAccess = data['privacy']?['locationAccess'] ?? true;
            _showOnlineStatus = data['privacy']?['onlineStatus'] ?? true;
            
            // Load sync settings
            _autoSync = data['sync']?['autoSync'] ?? true;
            _syncOnWifiOnly = data['sync']?['wifiOnly'] ?? true;
            _backupData = data['sync']?['backup'] ?? true;
            _syncInterval = data['sync']?['interval'] ?? 30;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading profile: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Admin Profile',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.save, color: Colors.white),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileSection(),
            const SizedBox(height: 24),
            _buildAppPreferencesSection(),
            const SizedBox(height: 24),
            _buildNotificationSettingsSection(),
            const SizedBox(height: 24),
            _buildPrivacySettingsSection(),
            const SizedBox(height: 24),
            _buildDataSyncSection(),
            const SizedBox(height: 24),
            _buildAccountManagementSection(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return _buildSectionCard(
      title: 'User Profile Management',
      icon: Icons.person,
      children: [
        _buildTextField('Full Name', _nameController, Icons.person_outline),
        const SizedBox(height: 16),
        _buildTextField('Email', _emailController, Icons.email, enabled: false),
        const SizedBox(height: 16),
        _buildTextField('Phone Number', _phoneController, Icons.phone),
        const SizedBox(height: 16),
        _buildTextField('Organization', _organizationController, Icons.business),
        const SizedBox(height: 16),
        _buildTextField('Position', _positionController, Icons.work),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _updateProfile,
                icon: const Icon(Icons.update),
                label: const Text('Update Profile'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAppPreferencesSection() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return _buildSectionCard(
      title: 'App Preferences',
      icon: Icons.settings,
      children: [
        _buildSwitchTile(
          'Dark Mode',
          'Enable dark theme for better visibility',
          Icons.dark_mode,
          themeProvider.isDarkMode,
          (value) => themeProvider.setDarkMode(value),
        ),
        _buildDropdownTile(
          'Theme',
          'Choose your preferred theme',
          Icons.palette,
          themeProvider.selectedTheme,
          ['System', 'Light', 'Dark'],
          (value) => themeProvider.setThemeMode(value),
        ),
        _buildDropdownTile(
          'Language',
          'Select your preferred language',
          Icons.language,
          _selectedLanguage,
          ['English', 'Hindi', 'Marathi'],
          (value) => setState(() => _selectedLanguage = value),
        ),
        _buildSwitchTile(
          'Notifications',
          'Enable app notifications',
          Icons.notifications,
          _isNotificationsEnabled,
          (value) => setState(() => _isNotificationsEnabled = value),
        ),
        _buildSwitchTile(
          'Data Sync',
          'Enable cloud synchronization',
          Icons.sync,
          _isDataSyncEnabled,
          (value) => setState(() => _isDataSyncEnabled = value),
        ),
        _buildSwitchTile(
          'Privacy Mode',
          'Enhanced privacy protection',
          Icons.security,
          _isPrivacyModeEnabled,
          (value) => setState(() => _isPrivacyModeEnabled = value),
        ),
      ],
    );
  }

  Widget _buildNotificationSettingsSection() {
    return _buildSectionCard(
      title: 'Notification Settings',
      icon: Icons.notifications_active,
      children: [
        _buildSwitchTile(
          'Email Notifications',
          'Receive notifications via email',
          Icons.email,
          _emailNotifications,
          (value) => setState(() => _emailNotifications = value),
        ),
        _buildSwitchTile(
          'Push Notifications',
          'Receive push notifications',
          Icons.notifications,
          _pushNotifications,
          (value) => setState(() => _pushNotifications = value),
        ),
        _buildSwitchTile(
          'SMS Notifications',
          'Receive notifications via SMS',
          Icons.sms,
          _smsNotifications,
          (value) => setState(() => _smsNotifications = value),
        ),
        _buildSwitchTile(
          'Weekly Reports',
          'Receive weekly summary reports',
          Icons.assessment,
          _weeklyReports,
          (value) => setState(() => _weeklyReports = value),
        ),
        _buildSwitchTile(
          'Daily Alerts',
          'Receive daily farming alerts',
          Icons.warning,
          _dailyAlerts,
          (value) => setState(() => _dailyAlerts = value),
        ),
        _buildSwitchTile(
          'System Updates',
          'Receive system update notifications',
          Icons.system_update,
          _systemUpdates,
          (value) => setState(() => _systemUpdates = value),
        ),
      ],
    );
  }

  Widget _buildPrivacySettingsSection() {
    return _buildSectionCard(
      title: 'Privacy Settings',
      icon: Icons.privacy_tip,
      children: [
        _buildSwitchTile(
          'Share Analytics',
          'Share anonymous usage analytics',
          Icons.analytics,
          _shareAnalytics,
          (value) => setState(() => _shareAnalytics = value),
        ),
        _buildSwitchTile(
          'Share Usage Data',
          'Share detailed usage data for improvements',
          Icons.data_usage,
          _shareUsageData,
          (value) => setState(() => _shareUsageData = value),
        ),
        _buildSwitchTile(
          'Location Access',
          'Allow location-based features',
          Icons.location_on,
          _allowLocationAccess,
          (value) => setState(() => _allowLocationAccess = value),
        ),
        _buildSwitchTile(
          'Show Online Status',
          'Display your online status to others',
          Icons.online_prediction,
          _showOnlineStatus,
          (value) => setState(() => _showOnlineStatus = value),
        ),
      ],
    );
  }

  Widget _buildDataSyncSection() {
    return _buildSectionCard(
      title: 'Data Sync Settings',
      icon: Icons.cloud_sync,
      children: [
        _buildSwitchTile(
          'Auto Sync',
          'Automatically sync data in background',
          Icons.sync,
          _autoSync,
          (value) => setState(() => _autoSync = value),
        ),
        _buildSwitchTile(
          'Sync on WiFi Only',
          'Sync data only when connected to WiFi',
          Icons.wifi,
          _syncOnWifiOnly,
          (value) => setState(() => _syncOnWifiOnly = value),
        ),
        _buildSwitchTile(
          'Backup Data',
          'Automatically backup data to cloud',
          Icons.backup,
          _backupData,
          (value) => setState(() => _backupData = value),
        ),
        _buildSliderTile(
          'Sync Interval',
          'Data sync frequency (minutes)',
          Icons.timer,
          _syncInterval.toDouble(),
          5.0,
          120.0,
          (value) => setState(() => _syncInterval = value.round()),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _syncNow,
                icon: const Icon(Icons.sync),
                label: const Text('Sync Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _backupNow,
                icon: const Icon(Icons.backup),
                label: const Text('Backup Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAccountManagementSection() {
    return _buildSectionCard(
      title: 'Account Management',
      icon: Icons.account_circle,
      children: [
        ListTile(
          leading: const Icon(Icons.lock, color: Colors.blue),
          title: const Text('Change Password'),
          subtitle: const Text('Update your account password'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: _changePassword,
        ),
        ListTile(
          leading: const Icon(Icons.security, color: Colors.green),
          title: const Text('Two-Factor Authentication'),
          subtitle: const Text('Enable additional security'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: _setupTwoFactor,
        ),
        ListTile(
          leading: const Icon(Icons.download, color: Colors.purple),
          title: const Text('Export Data'),
          subtitle: const Text('Download your data'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: _exportData,
        ),
        ListTile(
          leading: const Icon(Icons.delete_forever, color: Colors.red),
          title: const Text('Delete Account'),
          subtitle: const Text('Permanently delete your account'),
          trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          onTap: _deleteAccount,
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Card(
      elevation: isDarkMode ? 4 : 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: const Color(0xFF2E7D32), size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {bool enabled = true}) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return TextField(
      controller: controller,
      enabled: enabled,
      style: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black87,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.grey[600],
        ),
        prefixIcon: Icon(
          icon, 
          color: isDarkMode ? Colors.white70 : Colors.grey[600],
        ),
        border: const OutlineInputBorder(),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: isDarkMode ? Colors.grey[600]! : Colors.grey[300]!,
          ),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF2E7D32)),
        ),
        filled: true,
        fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return ListTile(
      leading: Icon(
        icon, 
        color: isDarkMode ? Colors.white70 : Colors.grey[600],
      ),
      title: Text(
        title, 
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle, 
        style: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.grey[600], 
          fontSize: 12,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF2E7D32),
      ),
    );
  }

  Widget _buildDropdownTile(String title, String subtitle, IconData icon, String value, List<String> options, Function(String) onChanged) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return ListTile(
      leading: Icon(
        icon, 
        color: isDarkMode ? Colors.white70 : Colors.grey[600],
      ),
      title: Text(
        title, 
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      subtitle: Text(
        subtitle, 
        style: TextStyle(
          color: isDarkMode ? Colors.white70 : Colors.grey[600], 
          fontSize: 12,
        ),
      ),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: (newValue) => onChanged(newValue!),
        items: options.map((option) {
          return DropdownMenuItem(
            value: option,
            child: Text(
              option,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
          );
        }).toList(),
        underline: Container(),
        dropdownColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
      ),
    );
  }

  Widget _buildSliderTile(String title, String subtitle, IconData icon, double value, double min, double max, Function(double) onChanged) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return ListTile(
      leading: Icon(
        icon, 
        color: isDarkMode ? Colors.white70 : Colors.grey[600],
      ),
      title: Text(
        title, 
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: isDarkMode ? Colors.white : Colors.black87,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            subtitle, 
            style: TextStyle(
              color: isDarkMode ? Colors.white70 : Colors.grey[600], 
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / 5).round(),
            label: '${value.round()} min',
            onChanged: onChanged,
            activeColor: const Color(0xFF2E7D32),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'name': _nameController.text,
          'phone': _phoneController.text,
          'organization': _organizationController.text,
          'position': _positionController.text,
          'preferences': {
            'notifications': _isNotificationsEnabled,
            'dataSync': _isDataSyncEnabled,
            'privacyMode': _isPrivacyModeEnabled,
            'language': _selectedLanguage,
          },
          'notifications': {
            'email': _emailNotifications,
            'push': _pushNotifications,
            'sms': _smsNotifications,
            'weeklyReports': _weeklyReports,
            'dailyAlerts': _dailyAlerts,
            'systemUpdates': _systemUpdates,
          },
          'privacy': {
            'shareAnalytics': _shareAnalytics,
            'shareUsageData': _shareUsageData,
            'locationAccess': _allowLocationAccess,
            'onlineStatus': _showOnlineStatus,
          },
          'sync': {
            'autoSync': _autoSync,
            'wifiOnly': _syncOnWifiOnly,
            'backup': _backupData,
            'interval': _syncInterval,
          },
          'updatedAt': Timestamp.now(),
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error saving profile: $e')),
      );
    }
  }

  Future<void> _updateProfile() async {
    await _saveProfile();
  }

  void _syncNow() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data sync started...')),
    );
  }

  void _backupNow() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup process started...')),
    );
  }

  void _changePassword() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Change Password',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              obscureText: true,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                labelText: 'Current Password',
                labelStyle: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                labelText: 'New Password',
                labelStyle: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              obscureText: true,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              decoration: InputDecoration(
                labelText: 'Confirm New Password',
                labelStyle: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
                border: const OutlineInputBorder(),
                filled: true,
                fillColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.white,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password updated successfully')),
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _setupTwoFactor() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Two-factor authentication setup...')),
    );
  }

  void _exportData() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data export started...')),
    );
  }

  void _deleteAccount() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(
          'Delete Account',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        content: Text(
          'Are you sure you want to permanently delete your account? This action cannot be undone.',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Account deletion process started...')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _organizationController.dispose();
    _positionController.dispose();
    super.dispose();
  }
} 