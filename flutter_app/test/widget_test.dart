// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:precision_agri_farm/main.dart';

void main() {
  testWidgets('App launches with landing page', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PrecisionAgriApp());

    // Verify that the landing page loads
    expect(find.text('AgriSmart'), findsOneWidget);
    expect(find.text('Smart Farming for Modern India'), findsOneWidget);
    expect(find.text('Get Started Today'), findsOneWidget);
  });

  testWidgets('Navigation to login page works', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PrecisionAgriApp());

    // Find and tap the Sign In button
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    // Verify that we navigated to the login page
    expect(find.text('Precision Agri Farm'), findsOneWidget);
    expect(find.text('Smart Farming Solutions'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
