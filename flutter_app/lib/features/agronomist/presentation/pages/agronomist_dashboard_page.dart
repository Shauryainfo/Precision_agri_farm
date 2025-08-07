import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/sensor_service.dart';
import '../../../../core/models/sensor.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../chatbot/presentation/pages/chatbot_page.dart';
import '../../../ai/presentation/widgets/ai_recommendations_widget.dart';
import '../../../ai/presentation/widgets/sensor_ai_widget.dart';
import '../widgets/agronomist_stats_card.dart';
import '../widgets/agronomist_quick_actions.dart';
import '../widgets/agronomist_recent_activities.dart';
import 'crop_management_page.dart';
import 'soil_health_page.dart';
import 'irrigation_management_page.dart';
import 'pest_control_page.dart';
import 'research_page.dart';
import 'sustainability_page.dart';
import 'advisory_page.dart';
import 'tasks_page.dart';
import 'alerts_page.dart';
import 'profile_page.dart';
import 'weather_monitoring_page.dart';
import '../../../ai/presentation/pages/ai_recommendation_page.dart';
import '../../../sensors/presentation/pages/iot_sensors_page.dart';

class AgronomistDashboardPage extends StatefulWidget {
  const AgronomistDashboardPage({super.key});

  @override
  State<AgronomistDashboardPage> createState() => _AgronomistDashboardPageState();
}

class _AgronomistDashboardPageState extends State<AgronomistDashboardPage> {
  int _selectedIndex = 0;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    final l10n = AppLocalizations.of(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          l10n?.agronomistDashboard ?? 'Agronomist Dashboard',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AlertsPage()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AgronomistProfilePage()),
            ),
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildDrawer() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Drawer(
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[700]!, Colors.green[500]!],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.agriculture, size: 30, color: Colors.green),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Agronomist',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _auth.currentUser?.email ?? 'user@example.com',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  Icons.dashboard,
                  'Dashboard Overview',
                  0,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.agriculture,
                  'Crop Management',
                  1,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.eco,
                  'Soil Health',
                  2,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.water_drop,
                  'Irrigation Management',
                  3,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.bug_report,
                  'Pest Control',
                  4,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.science,
                  'Research & Development',
                  5,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.recycling,
                  'Sustainability',
                  6,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.support_agent,
                  'Advisory System',
                  7,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.assignment,
                  'Task Management',
                  8,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.wb_sunny,
                  'Weather Monitoring',
                  9,
                  isDarkMode,
                ),
                _buildDrawerItem(
                  Icons.warning,
                  'Alerts',
                  10,
                  isDarkMode,
                ),
                const Divider(),
                _buildDrawerItem(
                  Icons.settings,
                  'Settings',
                  10,
                  isDarkMode,
                ),
                ListTile(
                  leading: Icon(
                    Icons.logout,
                    color: isDarkMode ? Colors.white70 : Colors.grey[600],
                  ),
                  title: Text(
                    'Logout',
                    style: TextStyle(
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showLogoutDialog();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index, bool isDarkMode) {
    final isSelected = _selectedIndex == index;
    
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected 
          ? const Color(0xFF2E7D32)
          : (isDarkMode ? Colors.white70 : Colors.grey[600]),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected 
            ? const Color(0xFF2E7D32)
            : (isDarkMode ? Colors.white : Colors.black87),
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: isDarkMode 
        ? const Color(0xFF2E7D32).withOpacity(0.1)
        : const Color(0xFF2E7D32).withOpacity(0.1),
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        Navigator.pop(context);
      },
    );
  }

  Widget _buildBottomNavigationBar() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    final l10n = AppLocalizations.of(context);
    
    return BottomNavigationBar(
      currentIndex: _selectedIndex < 6 ? _selectedIndex : 0,
      type: BottomNavigationBarType.fixed,
      backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      selectedItemColor: const Color(0xFF2E7D32),
      unselectedItemColor: isDarkMode ? Colors.white70 : Colors.grey[600],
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
            label: l10n?.crops ?? 'Crops',
          ),
                  BottomNavigationBarItem(
            icon: const Icon(Icons.water_drop),
            label: l10n?.irrigation ?? 'Irrigation',
          ),
        BottomNavigationBarItem(
          icon: const Icon(Icons.psychology),
          label: 'AI Recommendations',
        ),
                  BottomNavigationBarItem(
            icon: const Icon(Icons.chat),
            label: l10n?.chatbot ?? 'Chatbot',
          ),
                  BottomNavigationBarItem(
            icon: const Icon(Icons.person),
            label: l10n?.profile ?? 'Profile',
          ),
      ],
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardOverview();
      case 1:
        return const CropManagementPage();
      case 2:
        return const IrrigationManagementPage();
      case 3:
        return const AIRecommendationPage();
      case 4:
        return const ChatbotPage();
      case 5:
        return const AgronomistProfilePage();
      default:
        return _buildDashboardOverview();
    }
  }

  Widget _buildDashboardOverview() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(isDarkMode),
            const SizedBox(height: 24),
            _buildStatsGrid(),
            const SizedBox(height: 24),
            _buildSensorConnectivityCard(),
            const SizedBox(height: 24),
            // AI Recommendations Widget
            AIRecommendationsWidget(
              title: 'Agronomist AI Insights',
              showDiseaseDetection: true,
              showQuickActions: true,
              onAnalysisComplete: (result) {
                // Handle analysis completion for agronomist
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Plant analysis completed: ${result['disease_name']}'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            AgronomistQuickActions(),
            const SizedBox(height: 24),
            _buildMenuCards(isDarkMode),
            const SizedBox(height: 24),
            AgronomistRecentActivities(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.agriculture,
                    color: Color(0xFF2E7D32),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your agricultural operations efficiently',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      children: [
        AgronomistStatsCard(
          title: 'Active Crops',
          value: '12',
          icon: Icons.agriculture,
          color: Colors.green,
        ),
        AgronomistStatsCard(
          title: 'Soil Tests',
          value: '8',
          icon: Icons.eco,
          color: Colors.brown,
        ),
        AgronomistStatsCard(
          title: 'Irrigation Zones',
          value: '5',
          icon: Icons.water_drop,
          color: Colors.blue,
        ),
        AgronomistStatsCard(
          title: 'Research Projects',
          value: '3',
          icon: Icons.science,
          color: Colors.purple,
        ),
      ],
    );
  }

  Widget _buildSettingsPage() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 2,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: isDarkMode ? 4 : 2,
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            child: ListTile(
              leading: Icon(
                Icons.dark_mode,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              title: Text(
                'Dark Mode',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Text(
                'Toggle dark theme',
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) => themeProvider.setDarkMode(value),
                activeColor: const Color(0xFF2E7D32),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: isDarkMode ? 4 : 2,
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            child: ListTile(
              leading: Icon(
                Icons.palette,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              title: Text(
                'Theme',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Text(
                themeProvider.selectedTheme,
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
              trailing: PopupMenuButton<String>(
                onSelected: (value) => themeProvider.setThemeMode(value),
                itemBuilder: (context) => [
                  'System',
                  'Light',
                  'Dark',
                ].map((theme) => PopupMenuItem(
                  value: theme,
                  child: Text(theme),
                )).toList(),
                child: Icon(
                  Icons.arrow_drop_down,
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogoutPage() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.logout,
              size: 64,
              color: Color(0xFF2E7D32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Logging out...',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuCards(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Access',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 1.1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildMenuCard(
              'Crop Management',
              Icons.agriculture,
              Colors.green,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CropManagementPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Soil Health',
              Icons.eco,
              Colors.brown,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SoilHealthPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Irrigation Management',
              Icons.water_drop,
              Colors.blue,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const IrrigationManagementPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Pest Control',
              Icons.bug_report,
              Colors.orange,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const PestControlPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Research & Development',
              Icons.science,
              Colors.purple,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ResearchPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Sustainability',
              Icons.recycling,
              Colors.teal,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SustainabilityPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Advisory System',
              Icons.support_agent,
              Colors.indigo,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AdvisoryPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Task Management',
              Icons.assignment,
              Colors.amber,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const TasksPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Weather Monitoring',
              Icons.wb_sunny,
              Colors.blue,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const WeatherMonitoringPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Alerts',
              Icons.warning,
              Colors.red,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AlertsPage()),
              ),
              isDarkMode,
            ),
            _buildMenuCard(
              'Profile & Settings',
              Icons.settings,
              Colors.grey,
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AgronomistProfilePage()),
              ),
              isDarkMode,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMenuCard(String title, IconData icon, Color color, VoidCallback onTap, bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await _logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() async {
    try {
      await AuthService().logout();
      // Navigate to login page or main app
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/',
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  Widget _buildSensorConnectivityCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: isDarkMode 
              ? [Colors.blue[700]!.withOpacity(0.2), Colors.blue[700]!.withOpacity(0.1)]
              : [Colors.blue[50]!, Colors.blue[100]!],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.sensors, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'IoT Sensor Connectivity',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Connect and manage ESP32 sensors via Bluetooth',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const IoTSensorsPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bluetooth_searching),
                    label: const Text('Connect Sensors'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showSensorStats();
                    },
                    icon: const Icon(Icons.analytics),
                    label: const Text('View Stats'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSensorStats() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sensor Statistics'),
        content: FutureBuilder<Map<String, dynamic>>(
          future: SensorService().getSensorStats(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            final stats = snapshot.data ?? {};
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatRow('Total Sensors', '${stats['totalSensors'] ?? 0}'),
                _buildStatRow('Online Sensors', '${stats['onlineSensors'] ?? 0}'),
                _buildStatRow('Offline Sensors', '${stats['offlineSensors'] ?? 0}'),
                _buildStatRow('Maintenance', '${stats['maintenanceSensors'] ?? 0}'),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const IoTSensorsPage(),
                ),
              );
            },
            child: const Text('Manage Sensors'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
} 