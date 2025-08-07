import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import '../../../../core/models/sensor.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../core/providers/dashboard_provider.dart';
import '../../../../core/services/sample_data_service.dart';
import '../../../../core/services/sensor_service.dart';
import '../widgets/stats_card.dart';
import '../widgets/recent_activities.dart';
import '../widgets/quick_actions.dart';
import '../widgets/weather_widget.dart';
import '../../../fields/presentation/pages/fields_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../ai/presentation/pages/ai_recommendations_page.dart';
import '../../../analytics/presentation/pages/analytics_page.dart';
import '../../../chatbot/presentation/pages/chatbot_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    // Initialize dashboard with real-time data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().initializeDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    
    // This dashboard is for Farmer role only. Use RoleBasedDashboard in main.dart for role-based routing.
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.appTitle ?? 'Precision Agri Farm'),
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              _showNotifications(context);
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              _showProfile(context);
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'sample_data') {
                _populateSampleData(context);
              }
            },
            itemBuilder: (context) => [
                              PopupMenuItem(
                  value: 'sample_data',
                  child: Row(
                    children: [
                      const Icon(Icons.data_usage),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.loadSampleData),
                    ],
                  ),
                ),
            ],
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: _buildBody(),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: AppTheme.primaryGreen,
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: l10n?.dashboard ?? 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.agriculture),
            label: l10n?.fields ?? 'Fields',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.sensors),
            label: l10n?.sensors ?? 'Sensors',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.analytics),
            label: l10n?.analytics ?? 'Analytics',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.psychology),
            label: l10n?.ailnsights ?? 'AI Insights',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat),
            label: l10n?.chatbot ?? 'Chatbot',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: l10n?.settings ?? 'Settings',
          ),
        ],
      ),
    );
  }

  Future<String?> _getUserRole() async {
    final user = AuthService().currentUser;
    if (user == null) return null;
    return await AuthService().getUserRole(user.uid);
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const FieldsPage();
      case 2:
        return _buildSensors();
      case 3:
        return _buildAnalytics();
      case 4:
        return const AIRecommendationsPage();
      case 5:
        return const ChatbotPage();
      case 6:
        return const SettingsPage();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final l10n = AppLocalizations.of(context);
    return Consumer<DashboardProvider>(
      builder: (context, dashboardProvider, child) {
        if (dashboardProvider.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (dashboardProvider.error != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[300],
                ),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context)!.errorLoadingDashboard,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  dashboardProvider.error!,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => dashboardProvider.refreshDashboard(),
                  child: Text(AppLocalizations.of(context)!.retry),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => dashboardProvider.refreshDashboard(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryGreen, AppTheme.primaryBlue],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                                              Text(
                          AppLocalizations.of(context)!.welcomeBack,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                                              Text(
                          l10n?.farmLookingGreat ?? 'Your farm is looking great!',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getGreeting(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(
                              Icons.refresh,
                              color: Colors.white,
                            ),
                            onPressed: () => context.read<DashboardProvider>().refreshDashboard(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Stats Cards
                Text(
                  l10n?.farmOverview ?? 'Farm Overview',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                const StatsCardsWidget(),

                const SizedBox(height: 24),

                // Weather Widget
                WeatherWidget(
                  weather: dashboardProvider.weather,
                ),

                const SizedBox(height: 24),

                // Quick Actions
                Text(
                  AppLocalizations.of(context)!.quickTasks,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                const QuickActionsWidget(),

                const SizedBox(height: 24),

                // Recent Activities
                Text(
                  l10n?.recentActivities ?? 'Recent Activities',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 16),
                const RecentActivitiesWidget(),

                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSensors() {
    final l10n = AppLocalizations.of(context);
    return Consumer<DashboardProvider>(
      builder: (context, dashboardProvider, child) {
        final sensors = dashboardProvider.sensors;
        
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context)!.iotSensors),
            backgroundColor: AppTheme.primaryBlue,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  _showAddSensorDialog(context);
                },
              ),
            ],
          ),
          body: sensors.isEmpty
              ? _buildEmptySensorsState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: sensors.length,
                  itemBuilder: (context, index) {
                    final sensor = sensors[index];
                    return _buildSensorCard(sensor);
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptySensorsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sensors,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noSensorsFound,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.addYourFirstSensor,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showAddSensorDialog(context),
            icon: const Icon(Icons.add),
            label: Text(AppLocalizations.of(context)!.addSensor),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryBlue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSensorCard(dynamic sensor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getSensorStatusColor(sensor.status).withValues(alpha: 0.1),
          child: Icon(
            _getSensorIcon(sensor.type),
            color: _getSensorStatusColor(sensor.status),
          ),
        ),
        title: Text(sensor.name),
        subtitle: Text('${sensor.type} • ${sensor.currentValue} ${sensor.unit}'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getSensorStatusColor(sensor.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            sensor.status,
            style: TextStyle(
              color: _getSensorStatusColor(sensor.status),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        onTap: () {
          _showSensorDetails(context, sensor);
        },
      ),
    );
  }

  Widget _buildAnalytics() {
    return const AnalyticsPage();
  }

  Widget _buildSettings() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.settings,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          
          // Settings Options
          _buildSettingsOption(
            icon: Icons.person_outline,
            title: AppLocalizations.of(context)!.profile,
            subtitle: AppLocalizations.of(context)!.manageYourAccountSettings,
            onTap: () => _showProfile(context),
          ),
          
          _buildSettingsOption(
            icon: Icons.notifications_outlined,
            title: AppLocalizations.of(context)!.notifications,
            subtitle: AppLocalizations.of(context)!.configureNotificationPreferences,
            onTap: () => _showNotifications(context),
          ),
          
          _buildSettingsOption(
            icon: Icons.security_outlined,
            title: AppLocalizations.of(context)!.security,
            subtitle: AppLocalizations.of(context)!.passwordAndSecuritySettings,
            onTap: () => _showSecuritySettings(context),
          ),
          
          _buildSettingsOption(
            icon: Icons.help_outline,
            title: AppLocalizations.of(context)!.helpSupport,
            subtitle: AppLocalizations.of(context)!.getHelpAndContactSupport,
            onTap: () => _showHelpSupport(context),
          ),
          
          _buildSettingsOption(
            icon: Icons.info_outline,
            title: AppLocalizations.of(context)!.about,
            subtitle: AppLocalizations.of(context)!.appVersionAndInformation,
            onTap: () => _showAbout(context),
          ),
          
          const SizedBox(height: 32),
          
          // Logout Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await AuthService().logout();
                if (mounted) {
                  Navigator.pushReplacementNamed(context, '/');
                }
              },
              icon: const Icon(Icons.logout),
              label: Text(AppLocalizations.of(context)!.logout),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          icon,
          color: AppTheme.primaryGreen,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppLocalizations.of(context)!.goodMorning;
    if (hour < 17) return AppLocalizations.of(context)!.goodAfternoon;
    return AppLocalizations.of(context)!.goodEvening;
  }

  Color _getSensorStatusColor(String status) {
    switch (status) {
      case 'Online':
        return Colors.green;
      case 'Offline':
        return Colors.red;
      case 'Maintenance':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getSensorIcon(String type) {
    switch (type) {
      case 'temperature':
        return Icons.thermostat;
      case 'humidity':
        return Icons.water_drop;
      case 'soil_moisture':
        return Icons.grass;
      case 'ph':
        return Icons.science;
      case 'npk':
        return Icons.eco;
      default:
        return Icons.sensors;
    }
  }

  Future<void> _populateSampleData(BuildContext context) async {
    try {
      final sampleDataService = SampleDataService();
      await sampleDataService.populateSampleData();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sample data loaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        
        // Refresh the dashboard
        context.read<DashboardProvider>().refreshDashboard();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading sample data: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showAddSensorDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    String name = '';
    String type = 'temperature';
    String location = '';
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.addSensor),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.sensorName),
                  validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.enterName : null,
                  onSaved: (v) => name = v ?? '',
                ),
                DropdownButtonFormField<String>(
                  value: type,
                  items: [
                    DropdownMenuItem(value: 'temperature', child: Text(AppLocalizations.of(context)!.temperature)),
                    DropdownMenuItem(value: 'humidity', child: Text(AppLocalizations.of(context)!.humidity)),
                    DropdownMenuItem(value: 'soil_moisture', child: Text(AppLocalizations.of(context)!.soilMoisture)),
                    DropdownMenuItem(value: 'ph', child: Text(AppLocalizations.of(context)!.ph)),
                    DropdownMenuItem(value: 'npk', child: Text(AppLocalizations.of(context)!.npk)),
                  ],
                  onChanged: (v) => type = v ?? 'temperature',
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.type),
                ),
                TextFormField(
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.location),
                  validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.enterLocation : null,
                  onSaved: (v) => location = v ?? '',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  final id = DateTime.now().millisecondsSinceEpoch.toString();
                  final sensor = Sensor(
                    id: id,
                    name: name,
                    type: type,
                    fieldId: '',
                    location: location,
                    currentValue: 0.0,
                    unit: type == 'temperature' ? '°C' : type == 'humidity' ? '%' : '',
                    status: AppLocalizations.of(context)!.online,
                    lastReading: DateTime.now(),
                    readings: {},
                    isActive: true,
                  );
                  final result = await SensorService().addSensor(sensor);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result ? AppLocalizations.of(context)!.sensorAdded : AppLocalizations.of(context)!.failedToAddSensor),
                    ),
                  );
                }
              },
              child: Text(AppLocalizations.of(context)!.add),
            ),
          ],
        );
      },
    );
  }

  void _showSensorDetails(BuildContext context, dynamic sensor) {
    // TODO: Implement sensor details
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sensor details for ${sensor.name}'),
        backgroundColor: AppTheme.primaryBlue,
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    // TODO: Implement notifications
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifications coming soon!'),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _showProfile(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfilePage(),
      ),
    );
  }

  void _showSecuritySettings(BuildContext context) {
    // TODO: Implement security settings
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.securitySettingsComingSoon),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _showHelpSupport(BuildContext context) {
    // TODO: Implement help and support
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.helpAndSupportComingSoon),
        backgroundColor: AppTheme.primaryGreen,
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Precision Agri Farm',
      applicationVersion: '1.0.0',
      applicationIcon: Icon(
        Icons.agriculture,
        size: 48,
        color: AppTheme.primaryGreen,
      ),
      children: [
        Text(
          AppLocalizations.of(context)!.comprehensiveFarmManagement,
        ),
      ],
    );
  }
}
