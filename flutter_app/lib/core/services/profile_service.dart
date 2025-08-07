import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileService {
  static final ProfileService _instance = ProfileService._internal();
  factory ProfileService() => _instance;
  ProfileService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }

  // Get real-time profile stream
  Stream<Map<String, dynamic>?> getProfileStream() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value(null);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return doc.data();
      }
      return null;
    });
  }

  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> profileData) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore.collection('users').doc(user.uid).update({
        ...profileData,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_profile', profileData.toString());

      return true;
    } catch (e) {
      print('Error updating profile: $e');
      return false;
    }
  }

  // Update profile picture
  Future<bool> updateProfilePicture(String imageUrl) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore.collection('users').doc(user.uid).update({
        'profilePicture': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      print('Error updating profile picture: $e');
      return false;
    }
  }

  // Get user preferences
  Future<Map<String, dynamic>> getUserPreferences() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return {};

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('preferences')
          .doc('settings')
          .get();

      if (doc.exists) {
        return doc.data() ?? {};
      }
      return {};
    } catch (e) {
      print('Error getting user preferences: $e');
      return {};
    }
  }

  // Update user preferences
  Future<bool> updateUserPreferences(Map<String, dynamic> preferences) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('preferences')
          .doc('settings')
          .set(preferences, SetOptions(merge: true));

      return true;
    } catch (e) {
      print('Error updating user preferences: $e');
      return false;
    }
  }

  // Get notification settings
  Future<Map<String, dynamic>> getNotificationSettings() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return {};

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('preferences')
          .doc('notifications')
          .get();

      if (doc.exists) {
        return doc.data() ?? {};
      }
      
      // Return default notification settings
      return {
        'pushNotifications': true,
        'emailNotifications': true,
        'weatherAlerts': true,
        'sensorAlerts': true,
        'harvestReminders': true,
        'irrigationAlerts': true,
      };
    } catch (e) {
      print('Error getting notification settings: $e');
      return {};
    }
  }

  // Update notification settings
  Future<bool> updateNotificationSettings(Map<String, dynamic> settings) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('preferences')
          .doc('notifications')
          .set(settings, SetOptions(merge: true));

      return true;
    } catch (e) {
      print('Error updating notification settings: $e');
      return false;
    }
  }

  // Get security settings
  Future<Map<String, dynamic>> getSecuritySettings() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return {};

      final doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('preferences')
          .doc('security')
          .get();

      if (doc.exists) {
        return doc.data() ?? {};
      }
      
      // Return default security settings
      return {
        'twoFactorAuth': false,
        'biometricAuth': false,
        'sessionTimeout': 30, // minutes
        'loginNotifications': true,
      };
    } catch (e) {
      print('Error getting security settings: $e');
      return {};
    }
  }

  // Update security settings
  Future<bool> updateSecuritySettings(Map<String, dynamic> settings) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('preferences')
          .doc('security')
          .set(settings, SetOptions(merge: true));

      return true;
    } catch (e) {
      print('Error updating security settings: $e');
      return false;
    }
  }

  // Change password
  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Re-authenticate user before changing password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);

      return true;
    } catch (e) {
      print('Error changing password: $e');
      return false;
    }
  }

  // Delete account
  Future<bool> deleteAccount(String password) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Re-authenticate user before deleting account
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      
      // Delete user data from Firestore
      await _firestore.collection('users').doc(user.uid).delete();
      
      // Delete user account
      await user.delete();

      return true;
    } catch (e) {
      print('Error deleting account: $e');
      return false;
    }
  }

  // Get user activity log
  Stream<List<Map<String, dynamic>>> getUserActivityLog() {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('activity_log')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Add activity log entry
  Future<void> addActivityLog(String action, String description) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('activity_log')
          .add({
        'action': action,
        'description': description,
        'timestamp': FieldValue.serverTimestamp(),
        'ipAddress': 'Unknown', // In a real app, you'd get this from the request
        'userAgent': 'Flutter App',
      });
    } catch (e) {
      print('Error adding activity log: $e');
    }
  }
} 