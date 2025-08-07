import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import 'firebase_options.dart';
import 'core/utils/localization_helper.dart';

import 'core/theme/app_theme.dart';
import 'core/providers/dashboard_provider.dart';
import 'core/providers/profile_provider.dart';
import 'core/providers/theme_provider.dart';
import 'core/providers/language_provider.dart';
import 'features/chatbot/presentation/providers/chatbot_provider.dart';
import 'features/landing/presentation/pages/landing_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/registration_page.dart';
import 'features/dashboard/presentation/pages/dashboard_page.dart';
import 'features/common/presentation/pages/not_found_page.dart';
import 'features/farmer_dashboard/farmer_dashboard_page.dart';
import 'features/agronomist/presentation/pages/agronomist_dashboard_page.dart';
import 'features/admin_dashboard/presentation/pages/admin_dashboard_page.dart';
import 'core/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure proper binding

  try {
    // Initialize Firebase with platform-specific options
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Initialize Firebase App Check
    await FirebaseAppCheck.instance.activate(
      androidProvider: AndroidProvider.playIntegrity,
      appleProvider: AppleProvider.appAttest,
    );

    print('Firebase initialized successfully');
  } catch (e) {
    print('Error initializing Firebase: $e');
    // Continue with app initialization even if Firebase fails
  }

  print('Starting app with Firebase for real-time functionality...');

  // Run the app
  runApp(const PrecisionAgriApp());
}

class PrecisionAgriApp extends StatelessWidget {
  const PrecisionAgriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
        ChangeNotifierProvider(create: (_) => ChatbotProvider()),
      ],
      child: Consumer2<ThemeProvider, LanguageProvider>(
        builder: (context, themeProvider, languageProvider, child) {
          return MaterialApp(
            title: 'Precision Agri Farm',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.getCurrentThemeMode(),
            locale: languageProvider.currentLocale,
            supportedLocales: const [
              Locale('en'), // English
              Locale('hi'), // Hindi
              Locale('mr'), // Marathi
            ],
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const AuthWrapper(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/register': (context) => const RegistrationPage(),
              '/dashboard': (context) => const RoleBasedDashboard(),
            },
            onUnknownRoute: (settings) {
              return MaterialPageRoute(
                builder: (context) => const NotFoundPage(),
              );
            },
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        
        if (snapshot.hasData) {
          // User is logged in, show appropriate dashboard
          return const RoleBasedDashboard();
        } else {
          // User is not logged in, show login page
          return const LoginPage();
        }
      },
    );
  }
}

class RoleBasedDashboard extends StatefulWidget {
  const RoleBasedDashboard({super.key});

  @override
  State<RoleBasedDashboard> createState() => _RoleBasedDashboardState();
}

class _RoleBasedDashboardState extends State<RoleBasedDashboard> {
  @override
  void initState() {
    super.initState();
    // Initialize theme when dashboard loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      themeProvider.initializeTheme();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _getDashboardWidget(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          // If there's an error (like Firestore permissions), show login page
          return const LoginPage();
        }
        return snapshot.data as Widget;
      },
    );
  }

  Future<Widget> _getDashboardWidget() async {
    try {
      final user = AuthService().currentUser;
      if (user == null) return const LoginPage();
      
      final role = await AuthService().getUserRole(user.uid);
      switch (role) {
        case 'Farmer':
          return const DashboardPage(); // Farmer dashboard
        case 'Agronomist':
          return const AgronomistDashboardPage();
        case 'Admin':
          return const AdminDashboardPage();
        default:
          // If role is null or unknown, show login page instead of NotFoundPage
          return const LoginPage();
      }
    } catch (e) {
      // If there's any error (like Firestore permissions), show login page
      print('Error getting user role: $e');
      return const LoginPage();
    }
  }
}
