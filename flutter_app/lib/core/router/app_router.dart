// Simplified router without external dependencies
// This file is kept for future use when dependencies are added
// Currently using basic MaterialApp routing in main.dart

import 'package:flutter/material.dart';

class AppRouter {
  // Placeholder for future router implementation
  static const String home = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String dashboard = '/dashboard';
  static const String fields = '/fields';
  static const String sensors = '/sensors';
  static const String analytics = '/analytics';
  static const String weather = '/weather';
  static const String fertilizer = '/fertilizer';
  static const String ai = '/ai';
  static const String settings = '/settings';
  static const String notFound = '/not-found';

  // Helper methods for navigation
  static void navigateToLogin(BuildContext context) {
    Navigator.pushNamed(context, login);
  }

  static void navigateToRegister(BuildContext context) {
    Navigator.pushNamed(context, register);
  }

  static void navigateToDashboard(BuildContext context) {
    Navigator.pushReplacementNamed(context, dashboard);
  }

  static void navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, home, (route) => false);
  }

  static void navigateToFields(BuildContext context) {
    Navigator.pushNamed(context, fields);
  }

  static void navigateToSensors(BuildContext context) {
    Navigator.pushNamed(context, sensors);
  }

  static void navigateToAnalytics(BuildContext context) {
    Navigator.pushNamed(context, analytics);
  }

  static void navigateToWeather(BuildContext context) {
    Navigator.pushNamed(context, weather);
  }

  static void navigateToFertilizer(BuildContext context) {
    Navigator.pushNamed(context, fertilizer);
  }

  static void navigateToAI(BuildContext context) {
    Navigator.pushNamed(context, ai);
  }

  static void navigateToSettings(BuildContext context) {
    Navigator.pushNamed(context, settings);
  }
}
