// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Precision Agri Farm';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signInToAccount => 'Sign in to your account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 6 characters';

  @override
  String get signIn => 'Sign In';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get register => 'Register';

  @override
  String get tryDemoAccount => 'Try Demo Account';

  @override
  String get loginFailed => 'Login failed. Please check your credentials.';

  @override
  String get error => 'Error';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get sensors => 'Sensors';

  @override
  String get analytics => 'Analytics';

  @override
  String get chatbot => 'Chatbot';

  @override
  String get profile => 'Profile';

  @override
  String get settings => 'Settings';

  @override
  String get loadSampleData => 'Load Sample Data';

  @override
  String get weatherInsights => 'Weather Insights';

  @override
  String get fieldManagement => 'Field Management';

  @override
  String get fieldDetails => 'Field Details';

  @override
  String get fertilizerManagement => 'Fertilizer Management';

  @override
  String get sensorManagement => 'Sensor Management';

  @override
  String get addSensor => 'Add Sensor';

  @override
  String get addFertilizer => 'Add Fertilizer';

  @override
  String get addReport => 'Add Report';

  @override
  String get reports => 'Reports';

  @override
  String get irrigationControl => 'Irrigation Control';

  @override
  String get irrigationLog => 'Irrigation Log:';

  @override
  String get noIrrigationActivity => 'No irrigation activity yet.';

  @override
  String get noFertilizerRecords => 'No fertilizer records yet.';

  @override
  String get noReportsYet => 'No reports yet.';

  @override
  String get amount => 'Amount';

  @override
  String get more => 'More';

  @override
  String get temperature => 'Temperature';

  @override
  String get humidity => 'Humidity';

  @override
  String get soilMoisture => 'Soil Moisture';

  @override
  String get ph => 'pH';

  @override
  String get npk => 'NPK';

  @override
  String get cancel => 'Cancel';

  @override
  String get add => 'Add';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get disconnectAll => 'Disconnect All';

  @override
  String get connecting => 'Connecting...';

  @override
  String get connected => 'Connected!';

  @override
  String get great => 'Great!';

  @override
  String get esp32SensorDevices => 'ESP32 Sensor Devices';

  @override
  String get addManualSensor => 'Add Manual Sensor';

  @override
  String get addEsp32Sensor => 'Add ESP32 Sensor';

  @override
  String get edit => 'Edit';

  @override
  String get view => 'View';

  @override
  String get retry => 'Retry';

  @override
  String get changePassword => 'Change Password';

  @override
  String get updateAccountPassword => 'Update your account password';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get permanentlyDeleteAccount => 'Permanently delete your account';

  @override
  String get logout => 'Logout';

  @override
  String get signOutAccount => 'Sign out of your account';

  @override
  String get editProfileComingSoon => 'Edit profile functionality coming soon!';

  @override
  String get editProfilePictureComingSoon =>
      'Edit profile picture functionality coming soon!';

  @override
  String get logoutConfirmation => 'Are you sure you want to logout?';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get notificationSettingsComingSoon =>
      'Notification Settings - Coming Soon';

  @override
  String get securitySettings => 'Security Settings';

  @override
  String get securitySettingsComingSoon => 'Security Settings - Coming Soon';

  @override
  String get preferences => 'Preferences';

  @override
  String get preferencesComingSoon => 'Preferences - Coming Soon';

  @override
  String get helpSupport => 'Help & Support';

  @override
  String get helpSupportComingSoon => 'Help & Support - Coming Soon';

  @override
  String get changePasswordComingSoon =>
      'Change password functionality - Coming Soon';

  @override
  String get deleteAccountComingSoon =>
      'Delete account functionality - Coming Soon';

  @override
  String get errorLoggingOut => 'Error logging out. Please try again.';

  @override
  String get securitySettingsComingSoonDialog =>
      'Security settings coming soon!';

  @override
  String get helpSupportComingSoonDialog => 'Help & Support coming soon!';

  @override
  String get aboutAgriSmart => 'About AgriSmart';

  @override
  String get version => 'Version: 1.0.0';

  @override
  String get ok => 'OK';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get english => 'English';

  @override
  String get hindi => 'हिंदी';

  @override
  String get marathi => 'मराठी';

  @override
  String get chatbotTitle => 'AI Assistant';

  @override
  String get clearChat => 'Clear Chat';

  @override
  String get loading => 'Loading...';

  @override
  String get errorOccurred => 'An error occurred';

  @override
  String get noData => 'No data available';

  @override
  String get unknown => 'Unknown';

  @override
  String get na => 'N/A';

  @override
  String get close => 'Close';

  @override
  String get confirm => 'Confirm';

  @override
  String errorScanningBluetooth(String error) {
    return 'Error scanning Bluetooth: $error';
  }

  @override
  String errorScanningWifi(String error) {
    return 'Error scanning WiFi: $error';
  }

  @override
  String connectedToDevice(String deviceName) {
    return 'Connected to $deviceName';
  }

  @override
  String failedToConnectToDevice(String deviceName) {
    return 'Failed to connect to $deviceName';
  }

  @override
  String errorConnecting(String error) {
    return 'Error connecting: $error';
  }

  @override
  String connectedToSensor(String sensorName) {
    return 'Connected to $sensorName';
  }

  @override
  String failedToConnectToSensor(String sensorName) {
    return 'Failed to connect to $sensorName';
  }

  @override
  String get disconnectedFromSensor => 'Disconnected from sensor';

  @override
  String errorDisconnecting(String error) {
    return 'Error disconnecting: $error';
  }

  @override
  String get disconnectedFromAllSensors => 'Disconnected from all sensors';

  @override
  String errorScanning(String error) {
    return 'Error scanning: $error';
  }

  @override
  String connectingToDevice(String deviceName) {
    return 'Connecting to $deviceName...';
  }

  @override
  String successfullyConnectedToDevice(String deviceName) {
    return 'Successfully connected to $deviceName';
  }

  @override
  String failedToConnectToDeviceError(String deviceName) {
    return 'Failed to connect to $deviceName';
  }

  @override
  String connectionError(String error) {
    return 'Connection error: $error';
  }

  @override
  String sensorTypeLocation(String sensorType, String location) {
    return '$sensorType • $location';
  }

  @override
  String get iotSensors => 'IoT Sensors';

  @override
  String get adminDashboard => 'Admin Dashboard';

  @override
  String get agronomists => 'Agronomists';

  @override
  String get crops => 'Crops';

  @override
  String get farmers => 'Farmers';

  @override
  String get irrigation => 'Irrigation';


}
