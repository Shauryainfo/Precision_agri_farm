import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Precision Agri Farm'**
  String get appTitle;

  /// Welcome back message
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// Subtitle on login page
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get signInToAccount;

  /// Email field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Email validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// Email format validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// Password validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// Password length validation message
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordMinLength;

  /// Sign in button text
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// Text before register link
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// Register link text
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light Theme'**
  String get lightTheme;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark Theme'**
  String get darkTheme;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemTheme;

  /// Demo account button text
  ///
  /// In en, this message translates to:
  /// **'Try Demo Account'**
  String get tryDemoAccount;

  /// Login error message
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please check your credentials.'**
  String get loginFailed;

  /// Error prefix
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Dashboard navigation label
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// Sensors navigation label
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get sensors;

  /// Analytics menu item
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// Chatbot navigation label
  ///
  /// In en, this message translates to:
  /// **'Chatbot'**
  String get chatbot;

  /// Profile section title
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Settings navigation label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Load sample data button
  ///
  /// In en, this message translates to:
  /// **'Load Sample Data'**
  String get loadSampleData;

  /// Weather insights page title
  ///
  /// In en, this message translates to:
  /// **'Weather Insights'**
  String get weatherInsights;

  /// Field management page title
  ///
  /// In en, this message translates to:
  /// **'Field Management'**
  String get fieldManagement;

  /// Field details page title
  ///
  /// In en, this message translates to:
  /// **'Field Details'**
  String get fieldDetails;

  /// Fertilizer management recommendation title
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Management'**
  String get fertilizerManagement;

  /// Sensor management page title
  ///
  /// In en, this message translates to:
  /// **'Sensor Management'**
  String get sensorManagement;

  /// Add sensor button text
  ///
  /// In en, this message translates to:
  /// **'Add Sensor'**
  String get addSensor;

  /// Add fertilizer button text
  ///
  /// In en, this message translates to:
  /// **'Add Fertilizer'**
  String get addFertilizer;

  /// Add report button text
  ///
  /// In en, this message translates to:
  /// **'Add Report'**
  String get addReport;

  /// Reports quick action title
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// Irrigation control page title
  ///
  /// In en, this message translates to:
  /// **'Irrigation Control'**
  String get irrigationControl;

  /// Irrigation log label
  ///
  /// In en, this message translates to:
  /// **'Irrigation Log:'**
  String get irrigationLog;

  /// No irrigation activity message
  ///
  /// In en, this message translates to:
  /// **'No irrigation activity yet.'**
  String get noIrrigationActivity;

  /// No fertilizer records message
  ///
  /// In en, this message translates to:
  /// **'No fertilizer records yet.'**
  String get noFertilizerRecords;

  /// No reports message
  ///
  /// In en, this message translates to:
  /// **'No reports yet.'**
  String get noReportsYet;

  /// Amount label
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// More label
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// Temperature sensor type
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// Humidity label
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// Soil moisture sensor type
  ///
  /// In en, this message translates to:
  /// **'Soil Moisture'**
  String get soilMoisture;

  /// Area label
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get area;

  /// Location field label
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// Start irrigation quick action title
  ///
  /// In en, this message translates to:
  /// **'Start Irrigation'**
  String get startIrrigation;

  /// Start irrigation quick action subtitle
  ///
  /// In en, this message translates to:
  /// **'Activate irrigation system'**
  String get activateIrrigationSystem;

  /// Check sensors quick action title
  ///
  /// In en, this message translates to:
  /// **'Check Sensors'**
  String get checkSensors;

  /// Check sensors quick action subtitle
  ///
  /// In en, this message translates to:
  /// **'View sensor readings'**
  String get viewSensorReadings;

  /// Add field button text
  ///
  /// In en, this message translates to:
  /// **'Add Field'**
  String get addField;

  /// Add field quick action subtitle
  ///
  /// In en, this message translates to:
  /// **'Register new field'**
  String get registerNewField;

  /// Weather section title
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get weather;

  /// Weather quick action subtitle
  ///
  /// In en, this message translates to:
  /// **'Check weather forecast'**
  String get checkWeatherForecast;

  /// Fertilizer category
  ///
  /// In en, this message translates to:
  /// **'Fertilizer'**
  String get fertilizer;

  /// Fertilizer quick action subtitle
  ///
  /// In en, this message translates to:
  /// **'Manage fertilizer'**
  String get manageFertilizer;

  /// Reports quick action subtitle
  ///
  /// In en, this message translates to:
  /// **'Generate reports'**
  String get generateReports;

  /// pH sensor type
  ///
  /// In en, this message translates to:
  /// **'pH'**
  String get ph;

  /// NPK sensor type
  ///
  /// In en, this message translates to:
  /// **'NPK'**
  String get npk;

  /// Cancel button text
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Add button text
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// Connect button text
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// Disconnect button text
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// Disconnect all button text
  ///
  /// In en, this message translates to:
  /// **'Disconnect All'**
  String get disconnectAll;

  /// Connecting status
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// Connected status
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// Great button text
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get great;

  /// ESP32 devices dialog title
  ///
  /// In en, this message translates to:
  /// **'ESP32 Sensor Devices'**
  String get esp32SensorDevices;

  /// Manual sensor form title
  ///
  /// In en, this message translates to:
  /// **'Add Manual Sensor'**
  String get addManualSensor;

  /// Add ESP32 sensor title
  ///
  /// In en, this message translates to:
  /// **'Add ESP32 Sensor'**
  String get addEsp32Sensor;

  /// Edit action
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// View button text
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// Retry button text
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Change password title
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// Change password subtitle
  ///
  /// In en, this message translates to:
  /// **'Update your account password'**
  String get updateAccountPassword;

  /// Delete account title
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// Delete account subtitle
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account'**
  String get permanentlyDeleteAccount;

  /// Logout menu item
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Logout subtitle
  ///
  /// In en, this message translates to:
  /// **'Sign out of your account'**
  String get signOutAccount;

  /// Edit profile coming soon message
  ///
  /// In en, this message translates to:
  /// **'Edit profile functionality coming soon!'**
  String get editProfileComingSoon;

  /// Edit profile picture coming soon message
  ///
  /// In en, this message translates to:
  /// **'Edit profile picture functionality coming soon!'**
  String get editProfilePictureComingSoon;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// Notification settings title
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// Notification settings coming soon message
  ///
  /// In en, this message translates to:
  /// **'Notification Settings - Coming Soon'**
  String get notificationSettingsComingSoon;

  /// Security settings title
  ///
  /// In en, this message translates to:
  /// **'Security Settings'**
  String get securitySettings;

  /// Security settings coming soon message
  ///
  /// In en, this message translates to:
  /// **'Security settings coming soon!'**
  String get securitySettingsComingSoon;

  /// Preferences title
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// Preferences coming soon message
  ///
  /// In en, this message translates to:
  /// **'Preferences - Coming Soon'**
  String get preferencesComingSoon;

  /// Help and support section title
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupport;

  /// Help and support coming soon message
  ///
  /// In en, this message translates to:
  /// **'Help & Support - Coming Soon'**
  String get helpSupportComingSoon;

  /// Change password coming soon message
  ///
  /// In en, this message translates to:
  /// **'Change password functionality - Coming Soon'**
  String get changePasswordComingSoon;

  /// Delete account coming soon message
  ///
  /// In en, this message translates to:
  /// **'Delete account functionality - Coming Soon'**
  String get deleteAccountComingSoon;

  /// Error logging out message
  ///
  /// In en, this message translates to:
  /// **'Error logging out. Please try again.'**
  String get errorLoggingOut;

  /// Security settings coming soon dialog message
  ///
  /// In en, this message translates to:
  /// **'Security settings coming soon!'**
  String get securitySettingsComingSoonDialog;

  /// Help and support coming soon dialog message
  ///
  /// In en, this message translates to:
  /// **'Help & Support coming soon!'**
  String get helpSupportComingSoonDialog;

  /// About AgriSmart title
  ///
  /// In en, this message translates to:
  /// **'About AgriSmart'**
  String get aboutAgriSmart;

  /// Version text
  ///
  /// In en, this message translates to:
  /// **'Version: 1.0.0'**
  String get version;

  /// OK button text
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Language selection label
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Theme setting label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// English language name
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Hindi language name
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get hindi;

  /// Marathi language name
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get marathi;

  /// Chatbot page title
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get chatbotTitle;

  /// Clear chat menu item
  ///
  /// In en, this message translates to:
  /// **'Clear Chat'**
  String get clearChat;

  /// Loading message
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Generic error message
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No data message
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noData;

  /// Unknown status
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// Not available
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get na;

  /// Close button text
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Confirm button text
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Error scanning Bluetooth message
  ///
  /// In en, this message translates to:
  /// **'Error scanning Bluetooth: {error}'**
  String errorScanningBluetooth(String error);

  /// Error scanning WiFi message
  ///
  /// In en, this message translates to:
  /// **'Error scanning WiFi: {error}'**
  String errorScanningWifi(String error);

  /// Connected to device message
  ///
  /// In en, this message translates to:
  /// **'Connected to {deviceName}'**
  String connectedToDevice(String deviceName);

  /// Failed to connect to device message
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to {deviceName}'**
  String failedToConnectToDevice(String deviceName);

  /// Error connecting message
  ///
  /// In en, this message translates to:
  /// **'Error connecting: {error}'**
  String errorConnecting(String error);

  /// Connected to sensor message
  ///
  /// In en, this message translates to:
  /// **'Connected to {sensorName}'**
  String connectedToSensor(String sensorName);

  /// Failed to connect to sensor message
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to {sensorName}'**
  String failedToConnectToSensor(String sensorName);

  /// Disconnected from sensor message
  ///
  /// In en, this message translates to:
  /// **'Disconnected from sensor'**
  String get disconnectedFromSensor;

  /// Error disconnecting message
  ///
  /// In en, this message translates to:
  /// **'Error disconnecting: {error}'**
  String errorDisconnecting(String error);

  /// Disconnected from all sensors message
  ///
  /// In en, this message translates to:
  /// **'Disconnected from all sensors'**
  String get disconnectedFromAllSensors;

  /// Error scanning message
  ///
  /// In en, this message translates to:
  /// **'Error scanning: {error}'**
  String errorScanning(String error);

  /// Connecting to device message
  ///
  /// In en, this message translates to:
  /// **'Connecting to {device}...'**
  String connectingToDevice(String device);

  /// Successfully connected message
  ///
  /// In en, this message translates to:
  /// **'Successfully connected to {device}'**
  String successfullyConnectedToDevice(String device);

  /// Failed to connect error message
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to {device}'**
  String failedToConnectToDeviceError(String device);

  /// Connection error message
  ///
  /// In en, this message translates to:
  /// **'Connection error: {error}'**
  String connectionError(String error);

  /// Sensor type and location display
  ///
  /// In en, this message translates to:
  /// **'{sensorType} • {location}'**
  String sensorTypeLocation(String sensorType, String location);

  /// IoT sensors page title
  ///
  /// In en, this message translates to:
  /// **'IoT Sensors'**
  String get iotSensors;

  /// Admin dashboard title
  ///
  /// In en, this message translates to:
  /// **'Admin Dashboard'**
  String get adminDashboard;

  /// Farmers navigation label
  ///
  /// In en, this message translates to:
  /// **'Farmers'**
  String get farmers;

  /// Agronomists navigation label
  ///
  /// In en, this message translates to:
  /// **'Agronomists'**
  String get agronomists;

  /// Login button text
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Agronomist dashboard title
  ///
  /// In en, this message translates to:
  /// **'Agronomist Dashboard'**
  String get agronomistDashboard;

  /// Crops navigation label
  ///
  /// In en, this message translates to:
  /// **'Crops'**
  String get crops;

  /// Irrigation menu item
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get irrigation;

  /// Chat input placeholder text
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// Clear chat confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear the chat?'**
  String get clearChatConfirmation;

  /// Fields navigation label
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get fields;

  /// AI insights navigation label
  ///
  /// In en, this message translates to:
  /// **'AI Insights'**
  String get ailnsights;

  /// Farm status message
  ///
  /// In en, this message translates to:
  /// **'Your farm is looking great!'**
  String get farmLookingGreat;

  /// Farm overview section title
  ///
  /// In en, this message translates to:
  /// **'Farm Overview'**
  String get farmOverview;

  /// Quick actions section title
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// Recent activities section title
  ///
  /// In en, this message translates to:
  /// **'Recent Activities'**
  String get recentActivities;

  /// Admin dashboard welcome message
  ///
  /// In en, this message translates to:
  /// **'Welcome, Administrator! Monitor all farm operations, manage users, and oversee system performance.'**
  String get welcomeAdministrator;

  /// Local farmers card title
  ///
  /// In en, this message translates to:
  /// **'Local Farmers'**
  String get localFarmers;

  /// Active crops card title
  ///
  /// In en, this message translates to:
  /// **'Active Crops'**
  String get activeCrops;

  /// Research projects menu item
  ///
  /// In en, this message translates to:
  /// **'Research Projects'**
  String get researchProjects;

  /// System alerts card title
  ///
  /// In en, this message translates to:
  /// **'System Alerts'**
  String get systemAlerts;

  /// View all button text
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// AI recommendation navigation label
  ///
  /// In en, this message translates to:
  /// **'AI Recommendation'**
  String get aiRecommendation;

  /// Management sections title
  ///
  /// In en, this message translates to:
  /// **'Management Sections'**
  String get managementSections;

  /// Completed status
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// Crop improvement project type
  ///
  /// In en, this message translates to:
  /// **'Crop Improvement'**
  String get cropImprovement;

  /// AI recommendations navigation label
  ///
  /// In en, this message translates to:
  /// **'AI Recommendations'**
  String get aiRecommendations;

  /// Plant disease detection section title
  ///
  /// In en, this message translates to:
  /// **'🌱 Plant Disease Detection'**
  String get plantDiseaseDetection;

  /// Plant disease detection description
  ///
  /// In en, this message translates to:
  /// **'Upload a photo of your plant leaves to detect diseases and get treatment recommendations.'**
  String get analyzePlantHealthUsingAi;

  /// Analyze plant button text
  ///
  /// In en, this message translates to:
  /// **'Analyze Plant'**
  String get analyzePlant;

  /// Analyzing status text
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get analyzing;

  /// Analyze button text
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get analyze;

  /// Select image button text
  ///
  /// In en, this message translates to:
  /// **'Select Image'**
  String get selectImage;

  /// Change image button text
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// Recent disease analysis section title
  ///
  /// In en, this message translates to:
  /// **'Recent Disease Analysis'**
  String get recentDiseaseAnalysis;

  /// Severity label
  ///
  /// In en, this message translates to:
  /// **'Severity'**
  String get severity;

  /// Unknown time text
  ///
  /// In en, this message translates to:
  /// **'Unknown time'**
  String get unknownTime;

  /// Crop health monitoring recommendation title
  ///
  /// In en, this message translates to:
  /// **'Crop Health Monitoring'**
  String get cropHealthMonitoring;

  /// Crop health monitoring description
  ///
  /// In en, this message translates to:
  /// **'Regular monitoring of crop health can prevent disease outbreaks'**
  String get regularMonitoringCropHealth;

  /// Optimal irrigation recommendation title
  ///
  /// In en, this message translates to:
  /// **'Optimal Irrigation'**
  String get optimalIrrigation;

  /// Optimal irrigation description
  ///
  /// In en, this message translates to:
  /// **'Adjust irrigation based on soil moisture and weather conditions'**
  String get adjustIrrigationBasedOnSoil;

  /// Fertilizer management description
  ///
  /// In en, this message translates to:
  /// **'Use soil testing results to optimize fertilizer application'**
  String get useSoilTestingResults;

  /// Gallery option for image source
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// Confidence percentage label
  ///
  /// In en, this message translates to:
  /// **'Confidence'**
  String get confidence;

  /// No recent activities message
  ///
  /// In en, this message translates to:
  /// **'No recent activities'**
  String get noRecentActivities;

  /// Irrigation started activity title
  ///
  /// In en, this message translates to:
  /// **'Irrigation Started'**
  String get irrigationStarted;

  /// Field irrigation system activated description
  ///
  /// In en, this message translates to:
  /// **'Field A1 irrigation system activated'**
  String get fieldIrrigationSystemActivated;

  /// Sensor alert activity title
  ///
  /// In en, this message translates to:
  /// **'Sensor Alert'**
  String get sensorAlert;

  /// Soil moisture low alert description
  ///
  /// In en, this message translates to:
  /// **'Soil moisture low in Field B3'**
  String get soilMoistureLowInField;

  /// Fertilizer applied activity title
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Applied'**
  String get fertilizerApplied;

  /// NPK fertilizer applied description
  ///
  /// In en, this message translates to:
  /// **'NPK fertilizer applied to Field C2'**
  String get npkFertilizerAppliedToField;

  /// Weather update activity title
  ///
  /// In en, this message translates to:
  /// **'Weather Update'**
  String get weatherUpdate;

  /// Rain expected description
  ///
  /// In en, this message translates to:
  /// **'Rain expected in next 2 hours'**
  String get rainExpectedInNextHours;

  /// Crop health check activity title
  ///
  /// In en, this message translates to:
  /// **'Crop Health Check'**
  String get cropHealthCheck;

  /// Routine health check completed description
  ///
  /// In en, this message translates to:
  /// **'Routine health check completed'**
  String get routineHealthCheckCompleted;

  /// Minutes ago time format
  ///
  /// In en, this message translates to:
  /// **'{minutes} min ago'**
  String minutesAgo(int minutes);

  /// Hour ago time format
  ///
  /// In en, this message translates to:
  /// **'{hours} hour ago'**
  String hoursAgo(int hours);

  /// Hours ago time format
  ///
  /// In en, this message translates to:
  /// **'{hours} hours ago'**
  String hoursAgoPlural(int hours);

  /// Just now time format
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// Generic activity label
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// Active fields label
  ///
  /// In en, this message translates to:
  /// **'Active Fields'**
  String get activeFields;

  /// Total area in hectares label
  ///
  /// In en, this message translates to:
  /// **'Total Area hectares'**
  String get totalAreaHectares;

  /// Online sensors label
  ///
  /// In en, this message translates to:
  /// **'Online Sensors'**
  String get onlineSensors;

  /// Average temperature label
  ///
  /// In en, this message translates to:
  /// **'Avg Temperature'**
  String get avgTemperature;

  /// Feels like temperature label
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get feelsLike;

  /// Farm location label
  ///
  /// In en, this message translates to:
  /// **'Farm Location'**
  String get farmLocation;

  /// Quick tasks section title
  ///
  /// In en, this message translates to:
  /// **'Quick Tasks'**
  String get quickTasks;

  /// Robot navigation label
  ///
  /// In en, this message translates to:
  /// **'Robot'**
  String get robot;

  /// AI navigation label
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get ai;

  /// Sensor name field label
  ///
  /// In en, this message translates to:
  /// **'Sensor Name'**
  String get sensorName;

  /// Enter name validation message
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterName;

  /// Type field label
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// Enter location validation message
  ///
  /// In en, this message translates to:
  /// **'Enter location'**
  String get enterLocation;

  /// Sensor added success message
  ///
  /// In en, this message translates to:
  /// **'Sensor added!'**
  String get sensorAdded;

  /// Sensor add failure message
  ///
  /// In en, this message translates to:
  /// **'Failed to add sensor'**
  String get failedToAddSensor;

  /// Add new field page title
  ///
  /// In en, this message translates to:
  /// **'Add New Field'**
  String get addNewField;

  /// Field name label
  ///
  /// In en, this message translates to:
  /// **'Field Name'**
  String get fieldName;

  /// Field name validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter field name'**
  String get pleaseEnterFieldName;

  /// Area validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter area'**
  String get pleaseEnterArea;

  /// Valid number validation message
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get pleaseEnterValidNumber;

  /// Area unit label
  ///
  /// In en, this message translates to:
  /// **'Area Unit'**
  String get areaUnit;

  /// Hectares unit
  ///
  /// In en, this message translates to:
  /// **'Hectares'**
  String get hectares;

  /// Acres unit
  ///
  /// In en, this message translates to:
  /// **'Acres'**
  String get acres;

  /// Square meters unit
  ///
  /// In en, this message translates to:
  /// **'Square Meters'**
  String get squareMeters;

  /// Soil type label
  ///
  /// In en, this message translates to:
  /// **'Soil Type'**
  String get soilType;

  /// Loamy soil type
  ///
  /// In en, this message translates to:
  /// **'Loamy'**
  String get loamy;

  /// Clay soil type
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get clay;

  /// Sandy soil type
  ///
  /// In en, this message translates to:
  /// **'Sandy'**
  String get sandy;

  /// Silt soil type
  ///
  /// In en, this message translates to:
  /// **'Silt'**
  String get silt;

  /// Soil pH label
  ///
  /// In en, this message translates to:
  /// **'Soil pH'**
  String get soilPh;

  /// pH validation message
  ///
  /// In en, this message translates to:
  /// **'pH must be between 0 and 14'**
  String get phMustBeBetween0And14;

  /// Crop type label
  ///
  /// In en, this message translates to:
  /// **'Crop Type'**
  String get cropType;

  /// Wheat crop type
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get wheat;

  /// Rice crop type
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get rice;

  /// Corn crop type
  ///
  /// In en, this message translates to:
  /// **'Corn'**
  String get corn;

  /// Soybeans crop type
  ///
  /// In en, this message translates to:
  /// **'Soybeans'**
  String get soybeans;

  /// Cotton crop type
  ///
  /// In en, this message translates to:
  /// **'Cotton'**
  String get cotton;

  /// Notes label
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// Field added success message
  ///
  /// In en, this message translates to:
  /// **'Field added successfully!'**
  String get fieldAddedSuccessfully;

  /// Error adding field message
  ///
  /// In en, this message translates to:
  /// **'Error adding field: {error}'**
  String errorAddingField(String error);

  /// All filter option
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// North farm location
  ///
  /// In en, this message translates to:
  /// **'North Farm'**
  String get northFarm;

  /// South farm location
  ///
  /// In en, this message translates to:
  /// **'South Farm'**
  String get southFarm;

  /// East farm location
  ///
  /// In en, this message translates to:
  /// **'East Farm'**
  String get eastFarm;

  /// Hectares abbreviation
  ///
  /// In en, this message translates to:
  /// **'ha'**
  String get ha;

  /// Crop label
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// Moisture label
  ///
  /// In en, this message translates to:
  /// **'Moisture'**
  String get moisture;

  /// Active status
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// Needs irrigation status
  ///
  /// In en, this message translates to:
  /// **'Needs Irrigation'**
  String get needsIrrigation;

  /// Status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// Inactive status
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// Harvest action
  ///
  /// In en, this message translates to:
  /// **'Harvest'**
  String get harvest;

  /// No fields found message
  ///
  /// In en, this message translates to:
  /// **'No Fields Found'**
  String get noFieldsFound;

  /// Add first field message
  ///
  /// In en, this message translates to:
  /// **'Add your first field to get started'**
  String get addYourFirstField;

  /// Field map title
  ///
  /// In en, this message translates to:
  /// **'Field Map'**
  String get fieldMap;

  /// Interactive GPS mapping description
  ///
  /// In en, this message translates to:
  /// **'Interactive GPS field mapping will be implemented here.'**
  String get interactiveGpsMapping;

  /// Features label
  ///
  /// In en, this message translates to:
  /// **'Features:'**
  String get features;

  /// Real-time GPS tracking feature
  ///
  /// In en, this message translates to:
  /// **'• Real-time GPS tracking'**
  String get realTimeGpsTracking;

  /// Field boundary visualization feature
  ///
  /// In en, this message translates to:
  /// **'• Field boundary visualization'**
  String get fieldBoundaryVisualization;

  /// Area calculation feature
  ///
  /// In en, this message translates to:
  /// **'• Area calculation'**
  String get areaCalculation;

  /// Satellite imagery overlay feature
  ///
  /// In en, this message translates to:
  /// **'• Satellite imagery overlay'**
  String get satelliteImageryOverlay;

  /// Field history tracking feature
  ///
  /// In en, this message translates to:
  /// **'• Field history tracking'**
  String get fieldHistoryTracking;

  /// Editing action prefix
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get editing;

  /// Managing irrigation prefix
  ///
  /// In en, this message translates to:
  /// **'Managing irrigation for'**
  String get managingIrrigationFor;

  /// Managing fertilizer prefix
  ///
  /// In en, this message translates to:
  /// **'Managing fertilizer for'**
  String get managingFertilizerFor;

  /// Managing harvest prefix
  ///
  /// In en, this message translates to:
  /// **'Managing harvest for'**
  String get managingHarvestFor;

  /// Bluetooth connection section title
  ///
  /// In en, this message translates to:
  /// **'Connect Sensor via Bluetooth'**
  String get connectSensorViaBluetooth;

  /// Setup instructions label
  ///
  /// In en, this message translates to:
  /// **'Setup Instructions:'**
  String get setupInstructions;

  /// Sensor power instruction
  ///
  /// In en, this message translates to:
  /// **'Make sure your ESP32/Bluetooth-enabled sensor is powered on and in range.'**
  String get makeSureSensorPoweredOn;

  /// Scan and connect instruction
  ///
  /// In en, this message translates to:
  /// **'Tap below to scan and connect.'**
  String get tapToScanAndConnect;

  /// Auto-fill instruction
  ///
  /// In en, this message translates to:
  /// **'Once connected, sensor fields will auto-fill.'**
  String get onceConnectedAutoFill;

  /// Scan and connect button text
  ///
  /// In en, this message translates to:
  /// **'Scan & Connect Sensor'**
  String get scanAndConnectSensor;

  /// Scanning status label
  ///
  /// In en, this message translates to:
  /// **'Scanning Status:'**
  String get scanningStatus;

  /// Scanning in progress message
  ///
  /// In en, this message translates to:
  /// **'Scanning for ESP32 sensors...'**
  String get scanningForEsp32Sensors;

  /// Ready to scan message
  ///
  /// In en, this message translates to:
  /// **'Ready to scan for devices'**
  String get readyToScanForDevices;

  /// No devices found message
  ///
  /// In en, this message translates to:
  /// **'No ESP32 devices found'**
  String get noEsp32DevicesFound;

  /// Device not found instruction
  ///
  /// In en, this message translates to:
  /// **'Make sure your sensor is powered on and in range'**
  String get makeSureSensorPoweredOnAndInRange;

  /// Available sensors label
  ///
  /// In en, this message translates to:
  /// **'Available Sensors:'**
  String get availableSensors;

  /// ESP32 sensor default name
  ///
  /// In en, this message translates to:
  /// **'ESP32 Sensor'**
  String get esp32Sensor;

  /// Signal strength label
  ///
  /// In en, this message translates to:
  /// **'Signal'**
  String get signal;

  /// Scanning button text
  ///
  /// In en, this message translates to:
  /// **'Scanning...'**
  String get scanning;

  /// Scan button text
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get scan;

  /// Sensor data received message
  ///
  /// In en, this message translates to:
  /// **'Sensor data will now be automatically received and displayed.'**
  String get sensorDataWillBeReceived;

  /// Sensor list appearance message
  ///
  /// In en, this message translates to:
  /// **'The sensor will appear in your sensors list with real-time data.'**
  String get sensorWillAppearInList;

  /// BLE status message
  ///
  /// In en, this message translates to:
  /// **'BLE Status: {status}'**
  String bleStatus(String status);

  /// Disconnected status
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// ESP32 sensors section title
  ///
  /// In en, this message translates to:
  /// **'ESP32 Bluetooth Sensors'**
  String get esp32BluetoothSensors;

  /// Manage sensors button text
  ///
  /// In en, this message translates to:
  /// **'Manage ESP32 Sensors'**
  String get manageEsp32Sensors;

  /// Scan sensors button text
  ///
  /// In en, this message translates to:
  /// **'Scan for ESP32 Sensors'**
  String get scanForEsp32Sensors;

  /// Latest sensor data label
  ///
  /// In en, this message translates to:
  /// **'Latest BLE Sensor Data:'**
  String get latestBleSensorData;

  /// No sensors found message
  ///
  /// In en, this message translates to:
  /// **'No Sensors Found'**
  String get noSensorsFound;

  /// Add sensors instruction
  ///
  /// In en, this message translates to:
  /// **'Add sensors manually or connect via Bluetooth'**
  String get addSensorsManuallyOrConnect;

  /// Analytics and reports page title
  ///
  /// In en, this message translates to:
  /// **'Analytics & Reports'**
  String get analyticsAndReports;

  /// This week period
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// This month period
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// This quarter period
  ///
  /// In en, this message translates to:
  /// **'This Quarter'**
  String get thisQuarter;

  /// This year period
  ///
  /// In en, this message translates to:
  /// **'This Year'**
  String get thisYear;

  /// Last year period
  ///
  /// In en, this message translates to:
  /// **'Last Year'**
  String get lastYear;

  /// All fields option
  ///
  /// In en, this message translates to:
  /// **'All Fields'**
  String get allFields;

  /// Total revenue label
  ///
  /// In en, this message translates to:
  /// **'Total Revenue'**
  String get totalRevenue;

  /// Net profit label
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// Total yield label
  ///
  /// In en, this message translates to:
  /// **'Total Yield'**
  String get totalYield;

  /// Average yield per hectare label
  ///
  /// In en, this message translates to:
  /// **'Avg Yield/ha'**
  String get avgYieldPerHa;

  /// Yield trends section title
  ///
  /// In en, this message translates to:
  /// **'Yield Trends'**
  String get yieldTrends;

  /// Interactive yield chart label
  ///
  /// In en, this message translates to:
  /// **'Interactive Yield Chart'**
  String get interactiveYieldChart;

  /// Crop trends description
  ///
  /// In en, this message translates to:
  /// **'Wheat, Rice, Cotton trends over 6 months'**
  String get wheatRiceCottonTrends;

  /// Cost breakdown section title
  ///
  /// In en, this message translates to:
  /// **'Cost Breakdown'**
  String get costBreakdown;

  /// Pest control menu item
  ///
  /// In en, this message translates to:
  /// **'Pest Control'**
  String get pestControl;

  /// Labor category
  ///
  /// In en, this message translates to:
  /// **'Labor'**
  String get labor;

  /// Equipment category
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get equipment;

  /// Seeds category
  ///
  /// In en, this message translates to:
  /// **'Seeds'**
  String get seeds;

  /// Other category
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// Field performance section title
  ///
  /// In en, this message translates to:
  /// **'Field Performance'**
  String get fieldPerformance;

  /// Excellent status
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get excellent;

  /// Good status
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get good;

  /// Average status
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// Yield label
  ///
  /// In en, this message translates to:
  /// **'Yield'**
  String get yield;

  /// Revenue label
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get revenue;

  /// Profit label
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// ROI analysis section title
  ///
  /// In en, this message translates to:
  /// **'ROI Analysis'**
  String get roiAnalysis;

  /// Overall ROI label
  ///
  /// In en, this message translates to:
  /// **'Overall ROI'**
  String get overallRoi;

  /// Best field label
  ///
  /// In en, this message translates to:
  /// **'Best Field'**
  String get bestField;

  /// Average cost per hectare label
  ///
  /// In en, this message translates to:
  /// **'Avg Cost/ha'**
  String get avgCostPerHa;

  /// Profit per hectare label
  ///
  /// In en, this message translates to:
  /// **'Profit/ha'**
  String get profitPerHa;

  /// Key trends section title
  ///
  /// In en, this message translates to:
  /// **'Key Trends'**
  String get keyTrends;

  /// Yield increase trend
  ///
  /// In en, this message translates to:
  /// **'Yield per hectare increased by 12.5%'**
  String get yieldPerHectareIncreased;

  /// Fertilizer cost reduction trend
  ///
  /// In en, this message translates to:
  /// **'Fertilizer costs reduced by 8.3%'**
  String get fertilizerCostsReduced;

  /// Water usage optimization trend
  ///
  /// In en, this message translates to:
  /// **'Water usage optimized by 15.2%'**
  String get waterUsageOptimized;

  /// Labor efficiency improvement trend
  ///
  /// In en, this message translates to:
  /// **'Labor efficiency improved by 10.7%'**
  String get laborEfficiencyImproved;

  /// Export report dialog title
  ///
  /// In en, this message translates to:
  /// **'Export Report'**
  String get exportReport;

  /// Export as PDF option
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportAsPdf;

  /// Export as Excel option
  ///
  /// In en, this message translates to:
  /// **'Export as Excel'**
  String get exportAsExcel;

  /// Sharing report message
  ///
  /// In en, this message translates to:
  /// **'Sharing analytics report...'**
  String get sharingAnalyticsReport;

  /// Generating PDF report message
  ///
  /// In en, this message translates to:
  /// **'Generating PDF report...'**
  String get generatingPdfReport;

  /// Generating Excel report message
  ///
  /// In en, this message translates to:
  /// **'Generating Excel report...'**
  String get generatingExcelReport;

  /// AI insights title
  ///
  /// In en, this message translates to:
  /// **'AI Insights'**
  String get aiInsights;

  /// Image source selection dialog title
  ///
  /// In en, this message translates to:
  /// **'Select Image Source'**
  String get selectImageSource;

  /// Camera option for image source
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// Error picking image message
  ///
  /// In en, this message translates to:
  /// **'Error picking image: {error}'**
  String errorPickingImage(String error);

  /// Error analyzing image message
  ///
  /// In en, this message translates to:
  /// **'Error analyzing image: {error}'**
  String errorAnalyzingImage(String error);

  /// Irrigation optimization recommendation
  ///
  /// In en, this message translates to:
  /// **'Optimize Irrigation Schedule'**
  String get optimizeIrrigationSchedule;

  /// Irrigation recommendation description
  ///
  /// In en, this message translates to:
  /// **'Based on weather forecast, reduce irrigation frequency by 20% this week.'**
  String get basedOnWeatherForecastReduceIrrigation;

  /// Nitrogen fertilizer recommendation
  ///
  /// In en, this message translates to:
  /// **'Apply Nitrogen Fertilizer'**
  String get applyNitrogenFertilizer;

  /// Nitrogen deficiency recommendation description
  ///
  /// In en, this message translates to:
  /// **'Soil analysis shows nitrogen deficiency. Apply 50kg/ha of urea.'**
  String get soilAnalysisShowsNitrogenDeficiency;

  /// Aphid monitoring recommendation
  ///
  /// In en, this message translates to:
  /// **'Monitor for Aphids'**
  String get monitorForAphids;

  /// Aphid monitoring recommendation description
  ///
  /// In en, this message translates to:
  /// **'Weather conditions favor aphid development. Check crops regularly.'**
  String get weatherConditionsFavorAphidDevelopment;

  /// High priority/severity
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// Medium priority/severity
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// Low priority/severity
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// Dashboard loading error message
  ///
  /// In en, this message translates to:
  /// **'Error Loading Dashboard'**
  String get errorLoadingDashboard;

  /// Add first sensor instruction
  ///
  /// In en, this message translates to:
  /// **'Add your first sensor to start monitoring'**
  String get addYourFirstSensor;

  /// Profile section description
  ///
  /// In en, this message translates to:
  /// **'Manage your account settings'**
  String get manageYourAccountSettings;

  /// Notifications section title
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Notifications section description
  ///
  /// In en, this message translates to:
  /// **'Configure notification preferences'**
  String get configureNotificationPreferences;

  /// Security section title
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get security;

  /// Security section description
  ///
  /// In en, this message translates to:
  /// **'Password and security settings'**
  String get passwordAndSecuritySettings;

  /// Help and support section description
  ///
  /// In en, this message translates to:
  /// **'Get help and contact support'**
  String get getHelpAndContactSupport;

  /// About section title
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// About section description
  ///
  /// In en, this message translates to:
  /// **'App version and information'**
  String get appVersionAndInformation;

  /// Good morning greeting
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// Good afternoon greeting
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoon;

  /// Good evening greeting
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// Online status
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// Offline status
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Maintenance status
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenance;

  /// About app description
  ///
  /// In en, this message translates to:
  /// **'A comprehensive farm management application for precision agriculture.'**
  String get comprehensiveFarmManagement;

  /// Help and support coming soon message
  ///
  /// In en, this message translates to:
  /// **'Help and support coming soon!'**
  String get helpAndSupportComingSoon;

  /// Take photo button text
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get takePhoto;

  /// Change photo button text
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// Admin panel title
  ///
  /// In en, this message translates to:
  /// **'Admin Panel'**
  String get adminPanel;

  /// Dashboard overview menu item
  ///
  /// In en, this message translates to:
  /// **'Dashboard Overview'**
  String get dashboardOverview;

  /// Farmer management menu item
  ///
  /// In en, this message translates to:
  /// **'Farmer Management'**
  String get farmerManagement;

  /// Agronomist management menu item
  ///
  /// In en, this message translates to:
  /// **'Agronomist Management'**
  String get agronomistManagement;

  /// Crop management menu item
  ///
  /// In en, this message translates to:
  /// **'Crop Management'**
  String get cropManagement;

  /// Soil health menu item
  ///
  /// In en, this message translates to:
  /// **'Soil Health'**
  String get soilHealth;

  /// Advisory system menu item
  ///
  /// In en, this message translates to:
  /// **'Advisory System'**
  String get advisorySystem;

  /// Task management menu item
  ///
  /// In en, this message translates to:
  /// **'Task Management'**
  String get taskManagement;

  /// Alerts menu item
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alerts;

  /// User management menu item
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// System settings menu item
  ///
  /// In en, this message translates to:
  /// **'System Settings'**
  String get systemSettings;

  /// Admin AI insights title
  ///
  /// In en, this message translates to:
  /// **'Admin AI Insights'**
  String get adminAiInsights;

  /// No research projects message
  ///
  /// In en, this message translates to:
  /// **'No research projects yet'**
  String get noResearchProjectsYet;

  /// Add project button text
  ///
  /// In en, this message translates to:
  /// **'Add Project'**
  String get addProject;

  /// Untitled project fallback
  ///
  /// In en, this message translates to:
  /// **'Untitled Project'**
  String get untitledProject;

  /// General category
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// On hold status
  ///
  /// In en, this message translates to:
  /// **'On Hold'**
  String get onHold;

  /// Planning status
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get planning;

  /// In progress status
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get inProgress;

  /// Review status
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// Published status
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get published;

  /// Archived status
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// Cancelled status
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// Delayed status
  ///
  /// In en, this message translates to:
  /// **'Delayed'**
  String get delayed;

  /// Farmer management description
  ///
  /// In en, this message translates to:
  /// **'Manage farmer accounts and profiles'**
  String get manageFarmerAccountsAndProfiles;

  /// Agronomist management description
  ///
  /// In en, this message translates to:
  /// **'Manage agronomist accounts and profiles'**
  String get manageAgronomistAccountsAndProfiles;

  /// Crop management description
  ///
  /// In en, this message translates to:
  /// **'Monitor and manage crop data'**
  String get monitorAndManageCropData;

  /// Soil health description
  ///
  /// In en, this message translates to:
  /// **'Track soil health and testing'**
  String get trackSoilHealthAndTesting;

  /// Irrigation description
  ///
  /// In en, this message translates to:
  /// **'Manage irrigation systems'**
  String get manageIrrigationSystems;

  /// Pest control description
  ///
  /// In en, this message translates to:
  /// **'Monitor pest and disease alerts'**
  String get monitorPestAndDiseaseAlerts;

  /// Advisory system description
  ///
  /// In en, this message translates to:
  /// **'Manage advisory messages'**
  String get manageAdvisoryMessages;

  /// Task management description
  ///
  /// In en, this message translates to:
  /// **'Assign and track tasks'**
  String get assignAndTrackTasks;

  /// Alerts description
  ///
  /// In en, this message translates to:
  /// **'System alerts and notifications'**
  String get systemAlertsAndNotifications;

  /// User management description
  ///
  /// In en, this message translates to:
  /// **'Manage user accounts and roles'**
  String get manageUserAccountsAndRoles;

  /// System settings description
  ///
  /// In en, this message translates to:
  /// **'Configure system settings'**
  String get configureSystemSettings;

  /// User data overview title
  ///
  /// In en, this message translates to:
  /// **'User Data Overview'**
  String get userDataOverview;

  /// Farmer data title
  ///
  /// In en, this message translates to:
  /// **'Farmer Data'**
  String get farmerData;

  /// No farmers registered message
  ///
  /// In en, this message translates to:
  /// **'No farmers registered'**
  String get noFarmersRegistered;

  /// Unknown farmer fallback
  ///
  /// In en, this message translates to:
  /// **'Unknown Farmer'**
  String get unknownFarmer;

  /// No email fallback
  ///
  /// In en, this message translates to:
  /// **'No email'**
  String get noEmail;

  /// Agronomist data title
  ///
  /// In en, this message translates to:
  /// **'Agronomist Data'**
  String get agronomistData;

  /// No agronomists registered message
  ///
  /// In en, this message translates to:
  /// **'No agronomists registered'**
  String get noAgronomistsRegistered;

  /// Unknown agronomist fallback
  ///
  /// In en, this message translates to:
  /// **'Unknown Agronomist'**
  String get unknownAgronomist;

  /// Weather monitoring title
  ///
  /// In en, this message translates to:
  /// **'Weather Monitoring'**
  String get weatherMonitoring;

  /// Current weather title
  ///
  /// In en, this message translates to:
  /// **'Current Weather'**
  String get currentWeather;

  /// Partly cloudy weather
  ///
  /// In en, this message translates to:
  /// **'Partly Cloudy'**
  String get partlyCloudy;

  /// Wind label
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// Pressure label
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get pressure;

  /// View details button text
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// Agricultural alerts title
  ///
  /// In en, this message translates to:
  /// **'Agricultural Alerts'**
  String get agriculturalAlerts;

  /// Frost warning alert
  ///
  /// In en, this message translates to:
  /// **'Frost Warning'**
  String get frostWarning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
