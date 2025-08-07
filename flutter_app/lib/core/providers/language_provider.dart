import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';

class LanguageProvider extends ChangeNotifier {
  static const String _languageKey = 'selected_language';
  
  Locale _currentLocale = const Locale('hi');
  
  Locale get currentLocale => _currentLocale;
  
  // Supported locales
  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('hi'), // Hindi
    Locale('mr'), // Marathi
  ];
  
  LanguageProvider() {
    _loadSavedLanguage();
  }
  
  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedLanguageCode = prefs.getString(_languageKey);
      
      if (savedLanguageCode != null) {
        _currentLocale = Locale(savedLanguageCode);
        notifyListeners();
      }
    } catch (e) {
      print('Error loading saved language: $e');
    }
  }
  
  Future<void> setLanguage(String languageCode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_languageKey, languageCode);
      
      _currentLocale = Locale(languageCode);
      notifyListeners();
    } catch (e) {
      print('Error saving language preference: $e');
    }
  }
  
  String getCurrentLanguageName() {
    switch (_currentLocale.languageCode) {
      case 'en':
        return 'English';
      case 'hi':
        return 'हिंदी';
      case 'mr':
        return 'मराठी';
      default:
        return 'English';
    }
  }
  
  String getCurrentLanguageCode() {
    return _currentLocale.languageCode;
  }
  
  // Get localized language name using AppLocalizations
  String getLocalizedLanguageName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return getCurrentLanguageName();
    
    switch (_currentLocale.languageCode) {
      case 'en':
        return l10n.english;
      case 'hi':
        return l10n.hindi;
      case 'mr':
        return l10n.marathi;
      default:
        return l10n.english;
    }
  }
} 