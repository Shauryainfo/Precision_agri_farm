import 'package:flutter/foundation.dart';
import '../services/profile_service.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();

  Map<String, dynamic>? _userProfile;
  Map<String, dynamic> _notificationSettings = {};
  Map<String, dynamic> _securitySettings = {};
  List<Map<String, dynamic>> _activityLog = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  Map<String, dynamic>? get userProfile => _userProfile;
  Map<String, dynamic> get notificationSettings => _notificationSettings;
  Map<String, dynamic> get securitySettings => _securitySettings;
  List<Map<String, dynamic>> get activityLog => _activityLog;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize profile with real-time data
  void initializeProfile() {
    _isLoading = true;
    notifyListeners();

    _startProfileStream();
    _loadNotificationSettings();
    _loadSecuritySettings();
    _startActivityLogStream();
  }

  void _startProfileStream() {
    _profileService.getProfileStream().listen(
      (profile) {
        _userProfile = profile;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = 'Error loading profile: $error';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> _loadNotificationSettings() async {
    try {
      _notificationSettings = await _profileService.getNotificationSettings();
      notifyListeners();
    } catch (e) {
      print('Error loading notification settings: $e');
    }
  }

  Future<void> _loadSecuritySettings() async {
    try {
      _securitySettings = await _profileService.getSecuritySettings();
      notifyListeners();
    } catch (e) {
      print('Error loading security settings: $e');
    }
  }

  void _startActivityLogStream() {
    _profileService.getUserActivityLog().listen(
      (activityLog) {
        _activityLog = activityLog;
        notifyListeners();
      },
      onError: (error) {
        print('Error loading activity log: $error');
      },
    );
  }

  // Update profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _profileService.updateProfile(profileData);
      
      if (success) {
        await _profileService.addActivityLog(
          'PROFILE_UPDATE',
          'Profile information updated',
        );
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error updating profile: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update profile picture
  Future<bool> updateProfilePicture(String imageUrl) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _profileService.updateProfilePicture(imageUrl);
      
      if (success) {
        await _profileService.addActivityLog(
          'PROFILE_PICTURE_UPDATE',
          'Profile picture updated',
        );
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error updating profile picture: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update notification settings
  Future<bool> updateNotificationSettings(Map<String, dynamic> settings) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _profileService.updateNotificationSettings(settings);
      
      if (success) {
        _notificationSettings = settings;
        await _profileService.addActivityLog(
          'NOTIFICATION_SETTINGS_UPDATE',
          'Notification settings updated',
        );
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error updating notification settings: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update security settings
  Future<bool> updateSecuritySettings(Map<String, dynamic> settings) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _profileService.updateSecuritySettings(settings);
      
      if (success) {
        _securitySettings = settings;
        await _profileService.addActivityLog(
          'SECURITY_SETTINGS_UPDATE',
          'Security settings updated',
        );
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error updating security settings: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _profileService.changePassword(currentPassword, newPassword);
      
      if (success) {
        await _profileService.addActivityLog(
          'PASSWORD_CHANGE',
          'Password changed successfully',
        );
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error changing password: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Delete account
  Future<bool> deleteAccount(String password) async {
    try {
      _isLoading = true;
      notifyListeners();

      final success = await _profileService.deleteAccount(password);
      
      if (success) {
        await _profileService.addActivityLog(
          'ACCOUNT_DELETION',
          'Account deleted',
        );
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _error = 'Error deleting account: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Refresh profile data
  Future<void> refreshProfile() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _loadNotificationSettings();
      await _loadSecuritySettings();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error refreshing profile: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Get user display name
  String getUserDisplayName() {
    if (_userProfile != null) {
      return _userProfile!['name'] ?? 'User';
    }
    return 'User';
  }

  // Get user email
  String getUserEmail() {
    if (_userProfile != null) {
      return _userProfile!['email'] ?? '';
    }
    return '';
  }

  // Get user role
  String getUserRole() {
    if (_userProfile != null) {
      return _userProfile!['role'] ?? 'Farmer';
    }
    return 'Farmer';
  }

  // Get profile picture URL
  String? getProfilePictureUrl() {
    if (_userProfile != null) {
      return _userProfile!['profilePicture'];
    }
    return null;
  }

  // Check if notification is enabled
  bool isNotificationEnabled(String type) {
    return _notificationSettings[type] ?? false;
  }

  // Check if security feature is enabled
  bool isSecurityFeatureEnabled(String feature) {
    return _securitySettings[feature] ?? false;
  }

  // Get session timeout
  int getSessionTimeout() {
    return _securitySettings['sessionTimeout'] ?? 30;
  }

  @override
  void dispose() {
    super.dispose();
  }
} 