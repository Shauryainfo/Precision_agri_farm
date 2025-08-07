import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/sensor_service.dart';
import '../../../../core/models/sensor.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import '../../../../core/utils/localization_helper.dart';
import '../../../chatbot/presentation/pages/chatbot_page.dart';
import '../../../ai/presentation/widgets/ai_recommendations_widget.dart';
import '../../../ai/presentation/widgets/sensor_ai_widget.dart';
import '../widgets/admin_stats_card.dart';
import '../widgets/admin_quick_actions.dart';
import '../widgets/admin_recent_activities.dart';
import 'farmer_management_page.dart';
import 'crop_management_page.dart';
import 'soil_health_page.dart';
import 'irrigation_management_page.dart';
import 'pest_control_page.dart';
import 'research_projects_page.dart';
import 'advisory_system_page.dart';
import 'task_management_page.dart';
import 'alerts_page.dart';
import 'analytics_page.dart';
import 'user_management_page.dart';
import 'system_settings_page.dart';
import 'agronomist_management_page.dart';
import 'admin_profile_page.dart';
import '../../../ai/presentation/pages/ai_recommendation_page.dart';
import '../../../sensors/presentation/pages/iot_sensors_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  int _selectedIndex = 0;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)!.adminDashboard,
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
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AlertsPage())),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => _showAdminProfile(),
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
                  child: Icon(Icons.admin_panel_settings, size: 30, color: Colors.green),
                ),
                const SizedBox(height: 10),
                Text(
                  AppLocalizations.of(context)!.adminPanel,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _auth.currentUser?.email ?? 'admin@example.com',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                        _buildDrawerItem(Icons.dashboard_outlined, AppLocalizations.of(context)!.dashboardOverview, 0),
        const Divider(),
        _buildDrawerItem(Icons.agriculture, AppLocalizations.of(context)!.farmerManagement, 1),
        _buildDrawerItem(Icons.science, AppLocalizations.of(context)!.agronomistManagement, 11),
        _buildDrawerItem(Icons.spa_outlined, AppLocalizations.of(context)!.cropManagement, 2),
        _buildDrawerItem(Icons.eco_outlined, AppLocalizations.of(context)!.soilHealth, 3),
        _buildDrawerItem(Icons.opacity_outlined, AppLocalizations.of(context)!.irrigation, 4),
        _buildDrawerItem(Icons.bug_report_outlined, AppLocalizations.of(context)!.pestControl, 5),
        const Divider(),
        _buildDrawerItem(Icons.science_outlined, AppLocalizations.of(context)!.researchProjects, 6),
        _buildDrawerItem(Icons.support_agent_outlined, AppLocalizations.of(context)!.advisorySystem, 7),
        _buildDrawerItem(Icons.task_outlined, AppLocalizations.of(context)!.taskManagement, 8),
        _buildDrawerItem(Icons.warning_outlined, AppLocalizations.of(context)!.alerts, 9),
        const Divider(),
        _buildDrawerItem(Icons.analytics_outlined, AppLocalizations.of(context)!.analytics, 10),
        _buildDrawerItem(Icons.people_outline, AppLocalizations.of(context)!.userManagement, 11),
        _buildDrawerItem(Icons.settings_outlined, AppLocalizations.of(context)!.systemSettings, 12),
        const Divider(),
        _buildDrawerItem(Icons.logout, AppLocalizations.of(context)!.logout, 13),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return ListTile(
      leading: Icon(icon, color: _selectedIndex == index ? Colors.green[600] : Theme.of(context).textTheme.bodyMedium?.color),
      title: Text(
        title,
        style: TextStyle(
          color: _selectedIndex == index ? Colors.green[600] : Theme.of(context).textTheme.titleMedium?.color,
          fontWeight: _selectedIndex == index ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      selected: _selectedIndex == index,
      selectedTileColor: Colors.green[50],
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
    
    return BottomNavigationBar(
      currentIndex: _getBottomNavIndex(),
      onTap: (int index) {
        setState(() {
          _selectedIndex = _getSelectedIndexFromBottom(index);
        });
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.green[600],
      unselectedItemColor: Theme.of(context).textTheme.bodyMedium?.color,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.dashboard_outlined), label: AppLocalizations.of(context)!.dashboard),
        BottomNavigationBarItem(icon: const Icon(Icons.agriculture), label: AppLocalizations.of(context)!.farmers),
        BottomNavigationBarItem(icon: const Icon(Icons.science), label: AppLocalizations.of(context)!.agronomists),
        BottomNavigationBarItem(icon: const Icon(Icons.psychology), label: AppLocalizations.of(context)!.aiRecommendations),
        BottomNavigationBarItem(icon: const Icon(Icons.chat), label: AppLocalizations.of(context)!.chatbot),
        BottomNavigationBarItem(icon: const Icon(Icons.analytics_outlined), label: AppLocalizations.of(context)!.analytics),
      ],
    );
  }

  int _getBottomNavIndex() {
    switch (_selectedIndex) {
      case 0: return 0;
      case 1: return 1;
      case 11: return 2; // User Management (Agronomists)
      case 15: return 3; // AI Recommendation
      case 14: return 4; // Chatbot
      case 10: return 5; // Analytics
      default: return 0;
    }
  }

  int _getSelectedIndexFromBottom(int bottomIndex) {
    switch (bottomIndex) {
      case 0: return 0; // Overview
      case 1: return 1; // Farmers
      case 2: return 11; // Agronomists (User Management)
      case 3: return 15; // AI Recommendation
      case 4: return 14; // Chatbot
      case 5: return 10; // Analytics
      default: return 0;
    }
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardOverview();
      case 1:
        return const FarmerManagementPage();
      case 2:
        return const CropManagementPage();
      case 3:
        return const SoilHealthPage();
      case 4:
        return const IrrigationManagementPage();
      case 5:
        return const PestControlPage();
      case 6:
        return const ResearchProjectsPage();
      case 7:
        return const AdvisorySystemPage();
      case 8:
        return const TaskManagementPage();
      case 9:
        return const AlertsPage();
      case 10:
        return const AnalyticsPage();
      case 11:
        return const AgronomistManagementPage();
      case 12:
        return const SystemSettingsPage();
      case 14:
        return const ChatbotPage();
      case 15:
        return const AIRecommendationPage();
      case 13:
        _logout();
        return _buildDashboardOverview();
      default:
        return _buildDashboardOverview();
    }
  }

  Widget _buildDashboardOverview() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWelcomeCard(),
            const SizedBox(height: 16),
            _buildAdminStatsGrid(),
            const SizedBox(height: 16),
            _buildResearchProjectsCard(),
            const SizedBox(height: 16),
            _buildManagementCards(),
            const SizedBox(height: 16),
            _buildUserDataCards(),
            const SizedBox(height: 16),
            _buildWeatherSection(),
            const SizedBox(height: 16),
            _buildSensorConnectivityCard(),
            const SizedBox(height: 16),
            // AI Recommendations Widget
            AIRecommendationsWidget(
              title: AppLocalizations.of(context)!.adminAiInsights,
              showDiseaseDetection: true,
              showQuickActions: true,
              onAnalysisComplete: (result) {
                // Handle analysis completion for admin
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Analysis completed: ${result['disease_name']}'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            AdminQuickActions(
              onFarmerManagement: () => setState(() => _selectedIndex = 1),
              onCropManagement: () => setState(() => _selectedIndex = 2),
              onResearchProjects: () => setState(() => _selectedIndex = 6),
              onAnalytics: () => setState(() => _selectedIndex = 10),
            ),
            const SizedBox(height: 16),
            AdminRecentActivities(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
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
              ? [const Color(0xFF2E7D32).withOpacity(0.2), const Color(0xFF2E7D32).withOpacity(0.1)]
              : [Colors.green[50]!, Colors.green[100]!],
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[600],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.admin_panel_settings, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome, Administrator!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Monitor all farm operations, manage users, and oversee system performance',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResearchProjectsCard() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('research_projects').limit(3).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final projects = snapshot.data!.docs;
        final totalProjects = projects.length;
        final themeProvider = Provider.of<ThemeProvider>(context);
        final isDarkMode = themeProvider.isDarkModeActive(context);

        return Card(
          elevation: isDarkMode ? 4 : 2,
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.purple[700]!.withOpacity(0.2) : Colors.purple[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.science, color: Colors.purple[700], size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child:         Text(
          AppLocalizations.of(context)!.researchProjects,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleLarge?.color,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _selectedIndex = 6),
                      child: Text(
                        AppLocalizations.of(context)!.viewAll,
                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (projects.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.science_outlined, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          AppLocalizations.of(context)!.noResearchProjectsYet,
                          style: TextStyle(
                            fontSize: 16,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => setState(() => _selectedIndex = 6),
                          icon: const Icon(Icons.add),
                          label: Text(AppLocalizations.of(context)!.addProject),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple[600],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      ...projects.map((project) {
                        final data = project.data() as Map<String, dynamic>;
                        final title = data['title'] ?? AppLocalizations.of(context)!.untitledProject;
                        final status = data['status'] ?? AppLocalizations.of(context)!.unknown;
                        final category = data['category'] ?? AppLocalizations.of(context)!.general;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: isDarkMode ? Colors.grey[600]! : Colors.grey[200]!),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: _getStatusColor(status),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: Theme.of(context).textTheme.titleMedium?.color,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(status).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            status,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: _getStatusColor(status),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          category,
                                          style: TextStyle(
                                            fontSize: 10,
                                            color: Theme.of(context).textTheme.bodySmall?.color,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                                onPressed: () => setState(() => _selectedIndex = 6),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      if (totalProjects >= 3)
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => _selectedIndex = 6),
                            child: Text(
                              'View all $totalProjects projects',
                              style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'on hold':
        return Colors.orange;
      case 'planning':
        return Colors.purple;
      case 'in progress':
        return Colors.blue;
      case 'review':
        return Colors.amber;
      case 'published':
        return Colors.green;
      case 'archived':
        return Colors.grey;
      case 'cancelled':
        return Colors.red;
      case 'delayed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildManagementCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.managementSections,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.3,
          children: [
                         _buildManagementCard(
               AppLocalizations.of(context)!.farmerManagement,
               Icons.agriculture,
               Colors.blue,
               AppLocalizations.of(context)!.manageFarmerAccountsAndProfiles,
               () => setState(() => _selectedIndex = 1),
             ),
             _buildManagementCard(
               AppLocalizations.of(context)!.agronomistManagement,
               Icons.science,
               Colors.green,
               AppLocalizations.of(context)!.manageAgronomistAccountsAndProfiles,
               () => setState(() => _selectedIndex = 11),
             ),
            _buildManagementCard(
              AppLocalizations.of(context)!.cropManagement,
              Icons.spa_outlined,
              Colors.green,
              AppLocalizations.of(context)!.monitorAndManageCropData,
              () => setState(() => _selectedIndex = 2),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.soilHealth,
              Icons.eco_outlined,
              Colors.brown,
              AppLocalizations.of(context)!.trackSoilHealthAndTesting,
              () => setState(() => _selectedIndex = 3),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.irrigation,
              Icons.opacity_outlined,
              Colors.cyan,
              AppLocalizations.of(context)!.manageIrrigationSystems,
              () => setState(() => _selectedIndex = 4),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.pestControl,
              Icons.bug_report_outlined,
              Colors.red,
              AppLocalizations.of(context)!.monitorPestAndDiseaseAlerts,
              () => setState(() => _selectedIndex = 5),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.advisorySystem,
              Icons.support_agent_outlined,
              Colors.indigo,
              AppLocalizations.of(context)!.manageAdvisoryMessages,
              () => setState(() => _selectedIndex = 7),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.taskManagement,
              Icons.task_outlined,
              Colors.orange,
              AppLocalizations.of(context)!.assignAndTrackTasks,
              () => setState(() => _selectedIndex = 8),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.alerts,
              Icons.warning_outlined,
              Colors.red,
              AppLocalizations.of(context)!.systemAlertsAndNotifications,
              () => setState(() => _selectedIndex = 9),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.userManagement,
              Icons.people_outline,
              Colors.purple,
              AppLocalizations.of(context)!.manageUserAccountsAndRoles,
              () => setState(() => _selectedIndex = 11),
            ),
            _buildManagementCard(
              AppLocalizations.of(context)!.systemSettings,
              Icons.settings_outlined,
              Colors.grey,
              AppLocalizations.of(context)!.configureSystemSettings,
              () => setState(() => _selectedIndex = 12),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildManagementCard(String title, IconData icon, Color color, String description, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).textTheme.titleMedium?.color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  description,
                  style: TextStyle(
                    fontSize: 9,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserDataCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'User Data Overview',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildFarmerDataCard()),
            const SizedBox(width: 12),
            Expanded(child: _buildAgronomistDataCard()),
          ],
        ),
      ],
    );
  }

  Widget _buildFarmerDataCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('users').where('role', isEqualTo: 'Farmer').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Card(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final farmers = snapshot.data!.docs;
        
        return Card(
          elevation: isDarkMode ? 4 : 2,
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.blue[700]!.withOpacity(0.2) : Colors.blue[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.agriculture, color: Colors.blue[700], size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Farmer Data',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleMedium?.color,
                        ),
                      ),
                    ),
                    Text(
                      '${farmers.length}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (farmers.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.people_outline, size: 32, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'No farmers registered',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      ...farmers.take(3).map((farmer) {
                        final data = farmer.data() as Map<String, dynamic>;
                        final name = data['name'] ?? 'Unknown Farmer';
                        final email = data['email'] ?? 'No email';
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.blue[50],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: isDarkMode ? Colors.blue[600]! : Colors.blue[200]!),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.blue[100],
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : 'F',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue[700],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).textTheme.titleMedium?.color,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      email,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Theme.of(context).textTheme.bodySmall?.color,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      if (farmers.length > 3)
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => _selectedIndex = 1),
                            child: Text('View all ${farmers.length} farmers'),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAgronomistDataCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('users').where('role', isEqualTo: 'Agronomist').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Card(
            color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final agronomists = snapshot.data!.docs;
        
        return Card(
          elevation: isDarkMode ? 4 : 2,
          color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDarkMode ? Colors.green[700]!.withOpacity(0.2) : Colors.green[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(Icons.science, color: Colors.green[700], size: 18),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Agronomist Data',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.titleMedium?.color,
                        ),
                      ),
                    ),
                    Text(
                      '${agronomists.length}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (agronomists.isEmpty)
                  Center(
                    child: Column(
                      children: [
                        Icon(Icons.science_outlined, size: 32, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'No agronomists registered',
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      ...agronomists.take(3).map((agronomist) {
                        final data = agronomist.data() as Map<String, dynamic>;
                        final name = data['name'] ?? 'Unknown Agronomist';
                        final email = data['email'] ?? 'No email';
                        final specialization = data['specialization'] ?? 'General';
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.green[50],
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: isDarkMode ? Colors.green[600]! : Colors.green[200]!),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.green[100],
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Theme.of(context).textTheme.titleMedium?.color,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      specialization,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Theme.of(context).textTheme.bodySmall?.color,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      if (agronomists.length > 3)
                        Center(
                          child: TextButton(
                            onPressed: () => setState(() => _selectedIndex = 11),
                            child: Text('View all ${agronomists.length} agronomists'),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeatherSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weather Monitoring',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        const SizedBox(height: 12),
        _buildCurrentWeatherCard(),
        const SizedBox(height: 12),
        _buildWeatherForecastCard(),
        const SizedBox(height: 12),
        _buildAgriculturalAlertsCard(),
        const SizedBox(height: 12),
        _buildWeatherDataGrid(),
      ],
    );
  }

  Widget _buildCurrentWeatherCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.blue[100]!],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.wb_sunny, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Current Weather',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                Text(
                  '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '24°C',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.headlineLarge?.color,
                        ),
                      ),
                      Text(
                        'Partly Cloudy',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWeatherDetail('Humidity', '65%', Icons.opacity),
                      const SizedBox(height: 8),
                      _buildWeatherDetail('Wind', '12 km/h', Icons.air),
                      const SizedBox(height: 8),
                      _buildWeatherDetail('Pressure', '1013 hPa', Icons.compress),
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

  Widget _buildWeatherDetail(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Theme.of(context).textTheme.bodySmall?.color),
        const SizedBox(width: 8),
        Text(
          '$label: $value',
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherForecastCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.orange[700]!.withOpacity(0.2) : Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.calendar_today, color: Colors.orange[700], size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '7-Day Forecast',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View Details'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 7,
                itemBuilder: (context, index) {
                  final date = DateTime.now().add(Duration(days: index));
                  return Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: isDarkMode ? Colors.grey[600]! : Colors.grey[200]!),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '${date.day}/${date.month}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleSmall?.color,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Icon(Icons.wb_sunny, size: 20, color: Colors.orange[600]),
                        const SizedBox(height: 4),
                        Text(
                          '26°C',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).textTheme.titleMedium?.color,
                          ),
                        ),
                        Text(
                          '22°C',
                          style: TextStyle(
                            fontSize: 10,
                            color: Theme.of(context).textTheme.bodySmall?.color,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgriculturalAlertsCard() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.red[700]!.withOpacity(0.2) : Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.warning, color: Colors.red[700], size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Agricultural Alerts',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.titleLarge?.color,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDarkMode ? Colors.red[700]!.withOpacity(0.2) : Colors.red[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '3 Active',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildAlertItem(
              'Frost Warning',
              'Temperatures expected to drop below 0°C tonight',
              Icons.ac_unit,
              Colors.blue,
              'High',
            ),
            const SizedBox(height: 8),
            _buildAlertItem(
              'Heavy Rain Alert',
              'Expected rainfall of 50mm in next 24 hours',
              Icons.water_drop,
              Colors.blue,
              'Medium',
            ),
            const SizedBox(height: 8),
            _buildAlertItem(
              'Optimal Planting Window',
              'Perfect conditions for wheat planting this week',
              Icons.agriculture,
              Colors.green,
              'Info',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(String title, String description, IconData icon, Color color, String severity) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        severity,
                        style: const TextStyle(
                          fontSize: 8,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).textTheme.bodySmall?.color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeatherDataGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.4,
      children: [
        _buildWeatherDataCard('Temperature', '24°C', 'Min: 18°C, Max: 30°C', Icons.thermostat, Colors.red),
        _buildWeatherDataCard('Humidity', '65%', 'Comfortable range', Icons.opacity, Colors.blue),
        _buildWeatherDataCard('Rainfall', '0mm', 'Last 24 hours', Icons.water_drop, Colors.cyan),
        _buildWeatherDataCard('Wind Speed', '12 km/h', 'Direction: NE', Icons.air, Colors.grey),
        _buildWeatherDataCard('UV Index', '5', 'Moderate', Icons.wb_sunny, Colors.orange),
        _buildWeatherDataCard('Pressure', '1013 hPa', 'Stable', Icons.compress, Colors.purple),
      ],
    );
  }

  Widget _buildWeatherDataCard(String title, String value, String subtitle, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).textTheme.titleMedium?.color,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            Flexible(
              child: Text(
                subtitle,
                style: TextStyle(
                  fontSize: 9,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminStatsGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('admin_stats').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final stats = snapshot.data!.docs;
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.4,
          children: [
            AdminStatsCard(
              title: 'Total Farmers',
              value: stats.isNotEmpty ? (stats.first.data() as Map<String, dynamic>)['total_farmers']?.toString() ?? '0' : '0',
              icon: Icons.people,
              color: Colors.blue,
            ),
            AdminStatsCard(
              title: 'Active Crops',
              value: stats.isNotEmpty ? (stats.first.data() as Map<String, dynamic>)['active_crops']?.toString() ?? '0' : '0',
              icon: Icons.spa,
              color: Colors.green,
            ),
            AdminStatsCard(
              title: 'Research Projects',
              value: stats.isNotEmpty ? (stats.first.data() as Map<String, dynamic>)['research_projects']?.toString() ?? '0' : '0',
              icon: Icons.science,
              color: Colors.purple,
            ),
            AdminStatsCard(
              title: 'System Alerts',
              value: stats.isNotEmpty ? (stats.first.data() as Map<String, dynamic>)['system_alerts']?.toString() ?? '0' : '0',
              icon: Icons.warning,
              color: Colors.orange,
            ),
          ],
        );
      },
    );
  }

  void _showAdminProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AdminProfilePage()),
    );
  }

  void _logout() async {
    try {
      await _auth.signOut();
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/login');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Logout failed: $e')),
      );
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
                          color: Theme.of(context).textTheme.titleLarge?.color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Connect and manage ESP32 sensors via Bluetooth',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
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
                      // Show sensor stats or quick overview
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