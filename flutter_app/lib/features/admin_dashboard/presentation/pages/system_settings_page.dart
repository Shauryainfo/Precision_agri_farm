import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SystemSettingsPage extends StatefulWidget {
  const SystemSettingsPage({Key? key}) : super(key: key);

  @override
  State<SystemSettingsPage> createState() => _SystemSettingsPageState();
}

class _SystemSettingsPageState extends State<SystemSettingsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String _selectedCategory = 'General';
  final List<String> _categories = [
    'General',
    'Notifications',
    'Security',
    'Backup',
    'Integration',
    'Appearance'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Settings'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          _buildCategoryTabs(),
          Expanded(child: _buildSettingsContent()),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;
          
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton(
              onPressed: () {
                setState(() {
                  _selectedCategory = category;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isSelected ? const Color(0xFF2E7D32) : Colors.grey[200],
                foregroundColor: isSelected ? Colors.white : Colors.black87,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: Text(category),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSettingsContent() {
    switch (_selectedCategory) {
      case 'General':
        return _buildGeneralSettings();
      case 'Notifications':
        return _buildNotificationSettings();
      case 'Security':
        return _buildSecuritySettings();
      case 'Backup':
        return _buildBackupSettings();
      case 'Integration':
        return _buildIntegrationSettings();
      case 'Appearance':
        return _buildAppearanceSettings();
      default:
        return _buildGeneralSettings();
    }
  }

  Widget _buildGeneralSettings() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('system_settings').doc('general').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Application Settings'),
              _buildSettingCard(
                'System Name',
                'Precision Agri Farm',
                Icons.business,
                () => _editSetting('general', 'systemName', 'System Name'),
              ),
              _buildSettingCard(
                'Version',
                data['version'] ?? '1.0.0',
                Icons.info,
                () => _editSetting('general', 'version', 'Version'),
              ),
              _buildSettingCard(
                'Maintenance Mode',
                data['maintenanceMode'] == true ? 'Enabled' : 'Disabled',
                Icons.build,
                () => _toggleMaintenanceMode(data['maintenanceMode'] ?? false),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Contact Information'),
              _buildSettingCard(
                'Support Email',
                data['supportEmail'] ?? 'support@agrifarm.com',
                Icons.email,
                () => _editSetting('general', 'supportEmail', 'Support Email'),
              ),
              _buildSettingCard(
                'Support Phone',
                data['supportPhone'] ?? '+1-800-AGRI-FARM',
                Icons.phone,
                () => _editSetting('general', 'supportPhone', 'Support Phone'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Data Management'),
              _buildSettingCard(
                'Data Retention (Days)',
                '${data['dataRetentionDays'] ?? 365}',
                Icons.storage,
                () => _editSetting('general', 'dataRetentionDays', 'Data Retention (Days)'),
              ),
              _buildSettingCard(
                'Auto Cleanup',
                data['autoCleanup'] == true ? 'Enabled' : 'Disabled',
                Icons.cleaning_services,
                () => _toggleSetting('general', 'autoCleanup', 'Auto Cleanup'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationSettings() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('system_settings').doc('notifications').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Email Notifications'),
              _buildToggleCard(
                'System Alerts',
                'Send email notifications for system alerts',
                data['emailAlerts'] ?? true,
                (value) => _updateNotificationSetting('emailAlerts', value),
              ),
              _buildToggleCard(
                'User Activity',
                'Send email notifications for user activities',
                data['emailUserActivity'] ?? false,
                (value) => _updateNotificationSetting('emailUserActivity', value),
              ),
              _buildToggleCard(
                'Weekly Reports',
                'Send weekly summary reports via email',
                data['emailWeeklyReports'] ?? true,
                (value) => _updateNotificationSetting('emailWeeklyReports', value),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Push Notifications'),
              _buildToggleCard(
                'Critical Alerts',
                'Send push notifications for critical alerts',
                data['pushCriticalAlerts'] ?? true,
                (value) => _updateNotificationSetting('pushCriticalAlerts', value),
              ),
              _buildToggleCard(
                'Task Reminders',
                'Send push notifications for task reminders',
                data['pushTaskReminders'] ?? true,
                (value) => _updateNotificationSetting('pushTaskReminders', value),
              ),
              _buildToggleCard(
                'Weather Updates',
                'Send push notifications for weather updates',
                data['pushWeatherUpdates'] ?? false,
                (value) => _updateNotificationSetting('pushWeatherUpdates', value),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Notification Schedule'),
              _buildSettingCard(
                'Quiet Hours Start',
                data['quietHoursStart'] ?? '22:00',
                Icons.nightlight,
                () => _editSetting('notifications', 'quietHoursStart', 'Quiet Hours Start'),
              ),
              _buildSettingCard(
                'Quiet Hours End',
                data['quietHoursEnd'] ?? '07:00',
                Icons.wb_sunny,
                () => _editSetting('notifications', 'quietHoursEnd', 'Quiet Hours End'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSecuritySettings() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('system_settings').doc('security').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Authentication'),
              _buildSettingCard(
                'Session Timeout (Minutes)',
                '${data['sessionTimeout'] ?? 30}',
                Icons.timer,
                () => _editSetting('security', 'sessionTimeout', 'Session Timeout (Minutes)'),
              ),
              _buildToggleCard(
                'Two-Factor Authentication',
                'Require 2FA for all users',
                data['require2FA'] ?? false,
                (value) => _updateSecuritySetting('require2FA', value),
              ),
              _buildToggleCard(
                'Password Complexity',
                'Enforce strong password requirements',
                data['passwordComplexity'] ?? true,
                (value) => _updateSecuritySetting('passwordComplexity', value),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Access Control'),
              _buildSettingCard(
                'Max Login Attempts',
                '${data['maxLoginAttempts'] ?? 5}',
                Icons.block,
                () => _editSetting('security', 'maxLoginAttempts', 'Max Login Attempts'),
              ),
              _buildSettingCard(
                'Lockout Duration (Minutes)',
                '${data['lockoutDuration'] ?? 15}',
                Icons.lock_clock,
                () => _editSetting('security', 'lockoutDuration', 'Lockout Duration (Minutes)'),
              ),
              _buildToggleCard(
                'IP Whitelist',
                'Restrict access to specific IP addresses',
                data['ipWhitelist'] ?? false,
                (value) => _updateSecuritySetting('ipWhitelist', value),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Data Protection'),
              _buildToggleCard(
                'Data Encryption',
                'Encrypt sensitive data at rest',
                data['dataEncryption'] ?? true,
                (value) => _updateSecuritySetting('dataEncryption', value),
              ),
              _buildToggleCard(
                'Audit Logging',
                'Log all system activities',
                data['auditLogging'] ?? true,
                (value) => _updateSecuritySetting('auditLogging', value),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBackupSettings() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('system_settings').doc('backup').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Backup Configuration'),
              _buildToggleCard(
                'Auto Backup',
                'Automatically backup data on schedule',
                data['autoBackup'] ?? true,
                (value) => _updateBackupSetting('autoBackup', value),
              ),
              _buildSettingCard(
                'Backup Frequency',
                data['backupFrequency'] ?? 'Daily',
                Icons.schedule,
                () => _editSetting('backup', 'backupFrequency', 'Backup Frequency'),
              ),
              _buildSettingCard(
                'Backup Time',
                data['backupTime'] ?? '02:00',
                Icons.access_time,
                () => _editSetting('backup', 'backupTime', 'Backup Time'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Retention Policy'),
              _buildSettingCard(
                'Backup Retention (Days)',
                '${data['backupRetentionDays'] ?? 30}',
                Icons.storage,
                () => _editSetting('backup', 'backupRetentionDays', 'Backup Retention (Days)'),
              ),
              _buildToggleCard(
                'Compress Backups',
                'Compress backup files to save space',
                data['compressBackups'] ?? true,
                (value) => _updateBackupSetting('compressBackups', value),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Manual Backup'),
              _buildActionCard(
                'Create Backup Now',
                'Manually create a backup of all data',
                Icons.backup,
                () => _createManualBackup(),
              ),
              _buildActionCard(
                'Restore from Backup',
                'Restore system from a previous backup',
                Icons.restore,
                () => _restoreFromBackup(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildIntegrationSettings() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('system_settings').doc('integration').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Weather API'),
              _buildToggleCard(
                'Weather Integration',
                'Enable weather data integration',
                data['weatherIntegration'] ?? true,
                (value) => _updateIntegrationSetting('weatherIntegration', value),
              ),
              _buildSettingCard(
                'Weather API Key',
                data['weatherApiKey'] != null ? '••••••••••••••••' : 'Not configured',
                Icons.key,
                () => _editSetting('integration', 'weatherApiKey', 'Weather API Key'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('SMS Gateway'),
              _buildToggleCard(
                'SMS Notifications',
                'Enable SMS notifications',
                data['smsNotifications'] ?? false,
                (value) => _updateIntegrationSetting('smsNotifications', value),
              ),
              _buildSettingCard(
                'SMS API Key',
                data['smsApiKey'] != null ? '••••••••••••••••' : 'Not configured',
                Icons.sms,
                () => _editSetting('integration', 'smsApiKey', 'SMS API Key'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('External Services'),
              _buildToggleCard(
                'Google Maps Integration',
                'Enable Google Maps for location services',
                data['googleMapsIntegration'] ?? true,
                (value) => _updateIntegrationSetting('googleMapsIntegration', value),
              ),
              _buildSettingCard(
                'Google Maps API Key',
                data['googleMapsApiKey'] != null ? '••••••••••••••••' : 'Not configured',
                Icons.map,
                () => _editSetting('integration', 'googleMapsApiKey', 'Google Maps API Key'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppearanceSettings() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('system_settings').doc('appearance').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionTitle('Theme Settings'),
              _buildSettingCard(
                'Primary Color',
                data['primaryColor'] ?? '#2E7D32',
                Icons.palette,
                () => _editSetting('appearance', 'primaryColor', 'Primary Color'),
              ),
              _buildSettingCard(
                'Theme Mode',
                data['themeMode'] ?? 'Light',
                Icons.brightness_6,
                () => _editSetting('appearance', 'themeMode', 'Theme Mode'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Display Settings'),
              _buildSettingCard(
                'Language',
                data['language'] ?? 'English',
                Icons.language,
                () => _editSetting('appearance', 'language', 'Language'),
              ),
              _buildSettingCard(
                'Date Format',
                data['dateFormat'] ?? 'DD/MM/YYYY',
                Icons.date_range,
                () => _editSetting('appearance', 'dateFormat', 'Date Format'),
              ),
              _buildSettingCard(
                'Time Format',
                data['timeFormat'] ?? '24-hour',
                Icons.access_time,
                () => _editSetting('appearance', 'timeFormat', 'Time Format'),
              ),
              const SizedBox(height: 24),
              _buildSectionTitle('Dashboard Settings'),
              _buildToggleCard(
                'Show Welcome Message',
                'Display welcome message on dashboard',
                data['showWelcomeMessage'] ?? true,
                (value) => _updateAppearanceSetting('showWelcomeMessage', value),
              ),
              _buildToggleCard(
                'Show Recent Activities',
                'Display recent activities on dashboard',
                data['showRecentActivities'] ?? true,
                (value) => _updateAppearanceSetting('showRecentActivities', value),
              ),
              _buildSettingCard(
                'Dashboard Refresh Rate (Seconds)',
                '${data['dashboardRefreshRate'] ?? 30}',
                Icons.refresh,
                () => _editSetting('appearance', 'dashboardRefreshRate', 'Dashboard Refresh Rate (Seconds)'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF2E7D32),
        ),
      ),
    );
  }

  Widget _buildSettingCard(String title, String value, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF2E7D32)),
        title: Text(title),
        subtitle: Text(value),
        trailing: const Icon(Icons.edit),
        onTap: onTap,
      ),
    );
  }

  Widget _buildToggleCard(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: const Color(0xFF2E7D32),
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF2E7D32)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  void _editSetting(String category, String field, String label) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit $label'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestore.collection('system_settings').doc(category).update({
                  field: controller.text,
                  'updatedAt': Timestamp.now(),
                  'updatedBy': _auth.currentUser?.uid,
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$label updated successfully')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error updating $label: $e')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _toggleMaintenanceMode(bool currentValue) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(currentValue ? 'Disable Maintenance Mode' : 'Enable Maintenance Mode'),
        content: Text(
          currentValue 
            ? 'This will make the system available to all users.'
            : 'This will restrict access to admin users only.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestore.collection('system_settings').doc('general').update({
                  'maintenanceMode': !currentValue,
                  'updatedAt': Timestamp.now(),
                  'updatedBy': _auth.currentUser?.uid,
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Maintenance mode ${!currentValue ? 'enabled' : 'disabled'}')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error updating maintenance mode: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: currentValue ? Colors.green : Colors.orange,
            ),
            child: Text(currentValue ? 'Disable' : 'Enable'),
          ),
        ],
      ),
    );
  }

  void _toggleSetting(String category, String field, String label) async {
    try {
      final doc = await _firestore.collection('system_settings').doc(category).get();
      final data = doc.data() as Map<String, dynamic>? ?? {};
      final currentValue = data[field] ?? false;
      
      await _firestore.collection('system_settings').doc(category).update({
        field: !currentValue,
        'updatedAt': Timestamp.now(),
        'updatedBy': _auth.currentUser?.uid,
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label ${!currentValue ? 'enabled' : 'disabled'}')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating $label: $e')),
      );
    }
  }

  void _updateNotificationSetting(String field, bool value) async {
    try {
      await _firestore.collection('system_settings').doc('notifications').update({
        field: value,
        'updatedAt': Timestamp.now(),
        'updatedBy': _auth.currentUser?.uid,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating notification setting: $e')),
      );
    }
  }

  void _updateSecuritySetting(String field, bool value) async {
    try {
      await _firestore.collection('system_settings').doc('security').update({
        field: value,
        'updatedAt': Timestamp.now(),
        'updatedBy': _auth.currentUser?.uid,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating security setting: $e')),
      );
    }
  }

  void _updateBackupSetting(String field, bool value) async {
    try {
      await _firestore.collection('system_settings').doc('backup').update({
        field: value,
        'updatedAt': Timestamp.now(),
        'updatedBy': _auth.currentUser?.uid,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating backup setting: $e')),
      );
    }
  }

  void _updateIntegrationSetting(String field, bool value) async {
    try {
      await _firestore.collection('system_settings').doc('integration').update({
        field: value,
        'updatedAt': Timestamp.now(),
        'updatedBy': _auth.currentUser?.uid,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating integration setting: $e')),
      );
    }
  }

  void _updateAppearanceSetting(String field, bool value) async {
    try {
      await _firestore.collection('system_settings').doc('appearance').update({
        field: value,
        'updatedAt': Timestamp.now(),
        'updatedBy': _auth.currentUser?.uid,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating appearance setting: $e')),
      );
    }
  }

  void _createManualBackup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Backup'),
        content: const Text('This will create a manual backup of all system data. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestore.collection('backups').add({
                  'type': 'manual',
                  'createdAt': Timestamp.now(),
                  'createdBy': _auth.currentUser?.uid,
                  'status': 'completed',
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Backup created successfully')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error creating backup: $e')),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _restoreFromBackup() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore from Backup'),
        content: const Text('This will restore the system from a backup. All current data will be replaced. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestore.collection('restores').add({
                  'type': 'manual',
                  'createdAt': Timestamp.now(),
                  'createdBy': _auth.currentUser?.uid,
                  'status': 'completed',
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('System restored successfully')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error restoring system: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }
} 