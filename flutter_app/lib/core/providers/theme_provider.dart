import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  ThemeMode _themeMode = ThemeMode.system;
  bool _isDarkMode = false;
  String _selectedTheme = 'System';
  
  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _isDarkMode;
  String get selectedTheme => _selectedTheme;
  
  // Initialize theme
  Future<void> initializeTheme() async {
    await _loadThemeFromFirestore();
    await _loadThemeFromLocal();
    _applyTheme();
  }
  
  // Load theme from Firestore
  Future<void> _loadThemeFromFirestore() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final doc = await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          final data = doc.data()!;
          final preferences = data['preferences'] ?? {};
          
          _isDarkMode = preferences['darkMode'] ?? false;
          _selectedTheme = preferences['theme'] ?? 'System';
          
          _applyTheme();
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error loading theme from Firestore: $e');
    }
  }
  
  // Load theme from local storage
  Future<void> _loadThemeFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final localTheme = prefs.getString('theme_mode');
      final localDarkMode = prefs.getBool('is_dark_mode');
      
      if (localTheme != null) {
        _selectedTheme = localTheme;
      }
      
      if (localDarkMode != null) {
        _isDarkMode = localDarkMode;
      }
    } catch (e) {
      print('Error loading theme from local storage: $e');
    }
  }
  
  // Save theme to local storage
  Future<void> _saveThemeToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('theme_mode', _selectedTheme);
      await prefs.setBool('is_dark_mode', _isDarkMode);
    } catch (e) {
      print('Error saving theme to local storage: $e');
    }
  }
  
  // Save theme to Firestore
  Future<void> _saveThemeToFirestore() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'preferences.darkMode': _isDarkMode,
          'preferences.theme': _selectedTheme,
          'updatedAt': Timestamp.now(),
        });
      }
    } catch (e) {
      print('Error saving theme to Firestore: $e');
    }
  }
  
  // Apply theme based on current settings
  void _applyTheme() {
    switch (_selectedTheme) {
      case 'Light':
        _themeMode = ThemeMode.light;
        _isDarkMode = false;
        break;
      case 'Dark':
        _themeMode = ThemeMode.dark;
        _isDarkMode = true;
        break;
      case 'System':
      default:
        _themeMode = ThemeMode.system;
        // For system mode, we'll use the device's theme preference
        // but we can still track the user's preference
        break;
    }
  }
  
  // Toggle dark mode
  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    _selectedTheme = _isDarkMode ? 'Dark' : 'Light';
    _applyTheme();
    
    await _saveThemeToLocal();
    await _saveThemeToFirestore();
    notifyListeners();
  }
  
  // Set theme mode
  Future<void> setThemeMode(String theme) async {
    _selectedTheme = theme;
    _applyTheme();
    
    await _saveThemeToLocal();
    await _saveThemeToFirestore();
    notifyListeners();
  }
  
  // Set dark mode directly
  Future<void> setDarkMode(bool isDark) async {
    _isDarkMode = isDark;
    _selectedTheme = isDark ? 'Dark' : 'Light';
    _applyTheme();
    
    await _saveThemeToLocal();
    await _saveThemeToFirestore();
    notifyListeners();
  }
  
  // Get current theme mode for MaterialApp
  ThemeMode getCurrentThemeMode() {
    return _themeMode;
  }
  
  // Get current theme mode as string
  String getCurrentThemeModeString() {
    return _selectedTheme;
  }
  
  // Check if dark mode is active (considering system preference)
  bool isDarkModeActive(BuildContext context) {
    if (_selectedTheme == 'System') {
      return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
    return _isDarkMode;
  }
} 