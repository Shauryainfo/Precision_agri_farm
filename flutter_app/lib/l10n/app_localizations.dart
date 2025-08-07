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
/// import 'l10n/app_localizations.dart';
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

  /// Welcome message on login page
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

  /// Analytics navigation label
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get analytics;

  /// Chatbot navigation label
  ///
  /// In en, this message translates to:
  /// **'Chatbot'**
  String get chatbot;

  /// Profile navigation label
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// Settings navigation label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// Load sample data menu item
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

  /// Fertilizer management page title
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

  /// Reports page title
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

  /// Humidity sensor type
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// Soil moisture sensor type
  ///
  /// In en, this message translates to:
  /// **'Soil Moisture'**
  String get soilMoisture;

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

  /// Connecting status message
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get connecting;

  /// Connected status message
  ///
  /// In en, this message translates to:
  /// **'Connected!'**
  String get connected;

  /// Success message
  ///
  /// In en, this message translates to:
  /// **'Great!'**
  String get great;

  /// ESP32 sensor devices title
  ///
  /// In en, this message translates to:
  /// **'ESP32 Sensor Devices'**
  String get esp32SensorDevices;

  /// Add manual sensor title
  ///
  /// In en, this message translates to:
  /// **'Add Manual Sensor'**
  String get addManualSensor;

  /// Add ESP32 sensor title
  ///
  /// In en, this message translates to:
  /// **'Add ESP32 Sensor'**
  String get addEsp32Sensor;

  /// Edit button text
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

  /// Logout title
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
  /// **'Security Settings - Coming Soon'**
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

  /// Help and support title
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

  /// Language setting label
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
  /// **'हिंदी'**
  String get hindi;

  /// Marathi language name
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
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

  /// Unknown value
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
  /// **'Connecting to {deviceName}...'**
  String connectingToDevice(String deviceName);

  /// Successfully connected to device message
  ///
  /// In en, this message translates to:
  /// **'Successfully connected to {deviceName}'**
  String successfullyConnectedToDevice(String deviceName);

  /// Failed to connect to device error message
  ///
  /// In en, this message translates to:
  /// **'Failed to connect to {deviceName}'**
  String failedToConnectToDeviceError(String deviceName);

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

  String get lightTheme => "LightTheme";

  String get darkTheme => "darkTheme";

  String get systemTheme => "darkTheme";

  String get agronomistDashboard => "Agronomist";

  String get crops ;

  String get irrigation ;

  String get adminDashboard ;

  String get farmers ;

  String get agronomists ;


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
