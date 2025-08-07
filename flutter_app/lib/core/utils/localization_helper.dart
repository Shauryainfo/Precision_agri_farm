import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';

class LocalizationHelper {
  static const String _languageKey = 'selected_language';
  static const String _defaultLanguage = 'en';

  // Get the current locale from shared preferences
  static Future<Locale> getCurrentLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString(_languageKey) ?? _defaultLanguage;
    return Locale(languageCode);
  }

  // Set the current locale and save to shared preferences
  static Future<void> setCurrentLocale(BuildContext context, Locale locale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, locale.languageCode);
    
    // Rebuild the app with new locale
    if (context.mounted) {
      // This will trigger a rebuild with the new locale
      // The actual locale change is handled by the MaterialApp
    }
  }

  // Get the current language name
  static String getCurrentLanguageName(BuildContext context) {
    final locale = Localizations.localeOf(context);
    switch (locale.languageCode) {
      case 'en':
        return AppLocalizations.of(context)?.english ?? 'English';
      case 'hi':
        return AppLocalizations.of(context)?.hindi ?? 'Hindi';
      case 'mr':
        return AppLocalizations.of(context)?.marathi ?? 'Marathi';
      default:
        return AppLocalizations.of(context)?.english ?? 'English';
    }
  }

  // Get available languages
  static List<Map<String, String>> getAvailableLanguages(BuildContext context) {
    return [
      {
        'code': 'en',
        'name': AppLocalizations.of(context)?.english ?? 'English',
        'nativeName': 'English',
      },
      {
        'code': 'hi',
        'name': AppLocalizations.of(context)?.hindi ?? 'Hindi',
        'nativeName': 'हिंदी',
      },
      {
        'code': 'mr',
        'name': AppLocalizations.of(context)?.marathi ?? 'Marathi',
        'nativeName': 'मराठी',
      },
    ];
  }

  // Check if the current locale is RTL
  static bool isRTL(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'ar' || locale.languageCode == 'he';
  }

  // Get localized text with fallback
  static String getLocalizedText(BuildContext context, String key, [Map<String, String>? placeholders]) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return key;

    // This is a simplified approach - in a real app, you might want to use reflection
    // or a more sophisticated method to access localized strings dynamically
    switch (key) {
      case 'appTitle':
        return l10n.appTitle;
      case 'login':
        return l10n.login;
      case 'register':
        return l10n.register;
      case 'email':
        return l10n.email;
      case 'password':
        return l10n.password;
      case 'dashboard':
        return l10n.dashboard;
      case 'sensors':
        return l10n.sensors;
      case 'analytics':
        return l10n.analytics;
      case 'chatbot':
        return l10n.chatbot;
      case 'profile':
        return l10n.profile;
      case 'settings':
        return l10n.settings;
      case 'language':
        return l10n.language;
      case 'theme':
        return l10n.theme;
      case 'logout':
        return l10n.logout;
      case 'cancel':
        return l10n.cancel;
      case 'confirm':
        return l10n.confirm;
      case 'ok':
        return l10n.ok;
      case 'close':
        return l10n.close;
      case 'retry':
        return l10n.retry;
      case 'loading':
        return l10n.loading;
      case 'errorOccurred':
        return l10n.errorOccurred;
      case 'noData':
        return l10n.noData;
      case 'unknown':
        return l10n.unknown;
      case 'na':
        return l10n.na;
      default:
        return key;
    }
  }

  // Format localized string with placeholders
  static String formatLocalizedString(String template, Map<String, String> placeholders) {
    String result = template;
    placeholders.forEach((key, value) {
      result = result.replaceAll('{$key}', value);
    });
    return result;
  }
}

// Extension for easy access to localized strings
extension LocalizationExtension on BuildContext {
  AppLocalizations? get l10n => AppLocalizations.of(this);
  
  String get currentLanguageName => LocalizationHelper.getCurrentLanguageName(this);
  
  bool get isRTL => LocalizationHelper.isRTL(this);
  
  List<Map<String, String>> get availableLanguages => LocalizationHelper.getAvailableLanguages(this);
} 