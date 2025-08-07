import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AgronomistProfilePage extends StatefulWidget {
  const AgronomistProfilePage({super.key});
  @override
  State<AgronomistProfilePage> createState() => _AgronomistProfilePageState();
}

class _AgronomistProfilePageState extends State<AgronomistProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _qualificationController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _specializationController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  bool _loading = true;
  String? _error;
  bool _isEditing = false;
  
  // App Preferences
  bool _autoSync = true;
  bool _offlineMode = false;
  String _dataRefreshInterval = '15 minutes';
  
  // Notification Settings
  bool _pushNotifications = true;
  bool _emailNotifications = true;
  bool _smsNotifications = false;
  bool _cropAlerts = true;
  bool _weatherAlerts = true;
  bool _researchUpdates = true;
  bool _taskReminders = true;
  
  // Language Support
  String _selectedLanguage = 'English';
  final List<String> _languages = ['English', 'Hindi', 'Marathi'];
  
  // Data Sync Settings
  bool _syncCropData = true;
  bool _syncSoilData = true;
  bool _syncWeatherData = true;
  bool _syncResearchData = true;
  String _syncFrequency = 'Real-time';
  
  // Privacy Settings
  bool _shareAnalytics = true;
  bool _shareLocation = false;
  bool _shareCropData = true;
  bool _allowResearchParticipation = true;
  bool _publicProfile = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
    _loadSettings();
  }

  Future<void> _loadProfile() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _firestore.collection('agronomist_profiles').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          _nameController.text = data['name'] ?? '';
          _emailController.text = data['email'] ?? user.email ?? '';
          _phoneController.text = data['phone'] ?? '';
          _qualificationController.text = data['qualification'] ?? '';
          _experienceController.text = data['experience'] ?? '';
          _specializationController.text = data['specialization'] ?? '';
          _addressController.text = data['address'] ?? '';
          _bioController.text = data['bio'] ?? '';
        } else {
          _emailController.text = user.email ?? '';
        }
      }
      setState(() {
        _loading = false;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Failed to load profile: $e';
      });
    }
  }

  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _autoSync = prefs.getBool('autoSync') ?? true;
        _offlineMode = prefs.getBool('offlineMode') ?? false;
        _dataRefreshInterval = prefs.getString('dataRefreshInterval') ?? '15 minutes';
        _pushNotifications = prefs.getBool('pushNotifications') ?? true;
        _emailNotifications = prefs.getBool('emailNotifications') ?? true;
        _smsNotifications = prefs.getBool('smsNotifications') ?? false;
        _cropAlerts = prefs.getBool('cropAlerts') ?? true;
        _weatherAlerts = prefs.getBool('weatherAlerts') ?? true;
        _researchUpdates = prefs.getBool('researchUpdates') ?? true;
        _taskReminders = prefs.getBool('taskReminders') ?? true;
        _selectedLanguage = prefs.getString('selectedLanguage') ?? 'English';
        _syncCropData = prefs.getBool('syncCropData') ?? true;
        _syncSoilData = prefs.getBool('syncSoilData') ?? true;
        _syncWeatherData = prefs.getBool('syncWeatherData') ?? true;
        _syncResearchData = prefs.getBool('syncResearchData') ?? true;
        _syncFrequency = prefs.getString('syncFrequency') ?? 'Real-time';
        _shareAnalytics = prefs.getBool('shareAnalytics') ?? true;
        _shareLocation = prefs.getBool('shareLocation') ?? false;
        _shareCropData = prefs.getBool('shareCropData') ?? true;
        _allowResearchParticipation = prefs.getBool('allowResearchParticipation') ?? true;
        _publicProfile = prefs.getBool('publicProfile') ?? false;
      });
    } catch (e) {
      print('Error loading settings: $e');
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('agronomist_profiles').doc(user.uid).set({
          'name': _nameController.text,
          'email': _emailController.text,
          'phone': _phoneController.text,
          'qualification': _qualificationController.text,
          'experience': _experienceController.text,
          'specialization': _specializationController.text,
          'address': _addressController.text,
          'bio': _bioController.text,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
        
        setState(() => _isEditing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save profile: $e')),
      );
    }
  }

  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('autoSync', _autoSync);
      await prefs.setBool('offlineMode', _offlineMode);
      await prefs.setString('dataRefreshInterval', _dataRefreshInterval);
      await prefs.setBool('pushNotifications', _pushNotifications);
      await prefs.setBool('emailNotifications', _emailNotifications);
      await prefs.setBool('smsNotifications', _smsNotifications);
      await prefs.setBool('cropAlerts', _cropAlerts);
      await prefs.setBool('weatherAlerts', _weatherAlerts);
      await prefs.setBool('researchUpdates', _researchUpdates);
      await prefs.setBool('taskReminders', _taskReminders);
      await prefs.setString('selectedLanguage', _selectedLanguage);
      await prefs.setBool('syncCropData', _syncCropData);
      await prefs.setBool('syncSoilData', _syncSoilData);
      await prefs.setBool('syncWeatherData', _syncWeatherData);
      await prefs.setBool('syncResearchData', _syncResearchData);
      await prefs.setString('syncFrequency', _syncFrequency);
      await prefs.setBool('shareAnalytics', _shareAnalytics);
      await prefs.setBool('shareLocation', _shareLocation);
      await prefs.setBool('shareCropData', _shareCropData);
      await prefs.setBool('allowResearchParticipation', _allowResearchParticipation);
      await prefs.setBool('publicProfile', _publicProfile);
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save settings: $e')),
      );
    }
  }

  Future<void> _changePassword() async {
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New passwords do not match!')),
      );
      return;
    }

    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.updatePassword(_newPasswordController.text);
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password changed successfully!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to change password: $e')),
      );
    }
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text('Are you sure you want to delete your account? This action cannot be undone.'),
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
      try {
        final user = _auth.currentUser;
        if (user != null) {
          await _firestore.collection('agronomist_profiles').doc(user.uid).delete();
          await user.delete();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Account deleted successfully!')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete account: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: const Text('Profile & Settings'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveProfile,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    'User Profile Management',
                    Icons.person,
                    _buildProfileSection(),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'App Preferences',
                    Icons.settings,
                    _buildAppPreferencesSection(),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'Notification Settings',
                    Icons.notifications,
                    _buildNotificationSection(),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'Theme Configuration',
                    Icons.palette,
                    _buildThemeSection(isDarkMode, themeProvider),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'Language Support',
                    Icons.language,
                    _buildLanguageSection(),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'Data Sync Settings',
                    Icons.sync,
                    _buildDataSyncSection(),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'Privacy Settings',
                    Icons.privacy_tip,
                    _buildPrivacySection(),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    'Account Management',
                    Icons.security,
                    _buildAccountSection(),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, Widget content) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF2E7D32)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          if (!_isEditing) ...[
            _buildInfoRow('Name', _nameController.text),
            _buildInfoRow('Email', _emailController.text),
            _buildInfoRow('Phone', _phoneController.text),
            _buildInfoRow('Qualification', _qualificationController.text),
            _buildInfoRow('Experience', _experienceController.text),
            _buildInfoRow('Specialization', _specializationController.text),
            _buildInfoRow('Address', _addressController.text),
            _buildInfoRow('Bio', _bioController.text),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => setState(() => _isEditing = true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Edit Profile'),
              ),
            ),
          ] else ...[
            _buildTextField('Name', _nameController, Icons.person),
            _buildTextField('Email', _emailController, Icons.email),
            _buildTextField('Phone', _phoneController, Icons.phone),
            _buildTextField('Qualification', _qualificationController, Icons.school),
            _buildTextField('Experience', _experienceController, Icons.work),
            _buildTextField('Specialization', _specializationController, Icons.science),
            _buildTextField('Address', _addressController, Icons.location_on),
            _buildTextField('Bio', _bioController, Icons.description, maxLines: 3),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Save'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => setState(() => _isEditing = false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppPreferencesSection() {
    return Column(
      children: [
        _buildSwitchTile('Auto Sync', 'Automatically sync data with cloud', _autoSync, (value) {
          setState(() => _autoSync = value);
          _saveSettings();
        }),
        _buildSwitchTile('Offline Mode', 'Work without internet connection', _offlineMode, (value) {
          setState(() => _offlineMode = value);
          _saveSettings();
        }),
        _buildDropdownTile(
          'Data Refresh Interval',
          'How often to refresh data',
          _dataRefreshInterval,
          ['5 minutes', '15 minutes', '30 minutes', '1 hour'],
          (value) {
            setState(() => _dataRefreshInterval = value);
            _saveSettings();
          },
        ),
      ],
    );
  }

  Widget _buildNotificationSection() {
    return Column(
      children: [
        _buildSwitchTile('Push Notifications', 'Receive push notifications', _pushNotifications, (value) {
          setState(() => _pushNotifications = value);
          _saveSettings();
        }),
        _buildSwitchTile('Email Notifications', 'Receive email notifications', _emailNotifications, (value) {
          setState(() => _emailNotifications = value);
          _saveSettings();
        }),
        _buildSwitchTile('SMS Notifications', 'Receive SMS notifications', _smsNotifications, (value) {
          setState(() => _smsNotifications = value);
          _saveSettings();
        }),
        const Divider(),
        _buildSwitchTile('Crop Alerts', 'Notifications for crop issues', _cropAlerts, (value) {
          setState(() => _cropAlerts = value);
          _saveSettings();
        }),
        _buildSwitchTile('Weather Alerts', 'Weather-related notifications', _weatherAlerts, (value) {
          setState(() => _weatherAlerts = value);
          _saveSettings();
        }),
        _buildSwitchTile('Research Updates', 'Research project notifications', _researchUpdates, (value) {
          setState(() => _researchUpdates = value);
          _saveSettings();
        }),
        _buildSwitchTile('Task Reminders', 'Task and deadline reminders', _taskReminders, (value) {
          setState(() => _taskReminders = value);
          _saveSettings();
        }),
      ],
    );
  }

  Widget _buildThemeSection(bool isDarkMode, ThemeProvider themeProvider) {
    return Column(
      children: [
        _buildSwitchTile('Dark Theme', 'Use dark theme', isDarkMode, (value) {
          themeProvider.setDarkMode(value);
        }),
                 _buildDropdownTile(
           'Theme Mode',
           'Choose your preferred theme',
           themeProvider.getCurrentThemeModeString(),
           ['System', 'Light', 'Dark'],
           (value) {
             themeProvider.setThemeMode(value);
           },
         ),
      ],
    );
  }

  Widget _buildLanguageSection() {
    return Column(
      children: [
        _buildDropdownTile(
          'Language',
          'Select your preferred language',
          _selectedLanguage,
          _languages,
          (value) {
            setState(() => _selectedLanguage = value);
            _saveSettings();
          },
        ),
      ],
    );
  }

  Widget _buildDataSyncSection() {
    return Column(
      children: [
        _buildSwitchTile('Sync Crop Data', 'Sync crop management data', _syncCropData, (value) {
          setState(() => _syncCropData = value);
          _saveSettings();
        }),
        _buildSwitchTile('Sync Soil Data', 'Sync soil health data', _syncSoilData, (value) {
          setState(() => _syncSoilData = value);
          _saveSettings();
        }),
        _buildSwitchTile('Sync Weather Data', 'Sync weather information', _syncWeatherData, (value) {
          setState(() => _syncWeatherData = value);
          _saveSettings();
        }),
        _buildSwitchTile('Sync Research Data', 'Sync research projects', _syncResearchData, (value) {
          setState(() => _syncResearchData = value);
          _saveSettings();
        }),
        _buildDropdownTile(
          'Sync Frequency',
          'How often to sync data',
          _syncFrequency,
          ['Real-time', 'Every 5 minutes', 'Every 15 minutes', 'Manual'],
          (value) {
            setState(() => _syncFrequency = value);
            _saveSettings();
          },
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return Column(
      children: [
        _buildSwitchTile('Share Analytics', 'Share anonymous usage data', _shareAnalytics, (value) {
          setState(() => _shareAnalytics = value);
          _saveSettings();
        }),
        _buildSwitchTile('Share Location', 'Share location for weather data', _shareLocation, (value) {
          setState(() => _shareLocation = value);
          _saveSettings();
        }),
        _buildSwitchTile('Share Crop Data', 'Share crop data for research', _shareCropData, (value) {
          setState(() => _shareCropData = value);
          _saveSettings();
        }),
        _buildSwitchTile('Research Participation', 'Participate in research studies', _allowResearchParticipation, (value) {
          setState(() => _allowResearchParticipation = value);
          _saveSettings();
        }),
        _buildSwitchTile('Public Profile', 'Make profile visible to others', _publicProfile, (value) {
          setState(() => _publicProfile = value);
          _saveSettings();
        }),
      ],
    );
  }

  Widget _buildAccountSection() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: _showChangePasswordDialog,
          icon: const Icon(Icons.lock),
          label: const Text('Change Password'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2E7D32),
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _deleteAccount,
          icon: const Icon(Icons.delete_forever),
          label: const Text('Delete Account'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleMedium?.color,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not set' : value,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.isEmpty) {
            return '$label is required';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSwitchTile(String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: const Color(0xFF2E7D32),
    );
  }

  Widget _buildDropdownTile(String title, String subtitle, String value, List<String> options, ValueChanged<String> onChanged) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: DropdownButton<String>(
        value: value,
        items: options.map((option) => DropdownMenuItem(
          value: option,
          child: Text(option),
        )).toList(),
        onChanged: (newValue) {
          if (newValue != null) onChanged(newValue);
        },
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Change Password'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _currentPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Current Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'New Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirm New Password',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _changePassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
            ),
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }
}