import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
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
            onPressed: () => _showNotifications(),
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
    return Drawer(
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
                const Text(
                  'Admin Panel',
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
                _buildDrawerItem(Icons.dashboard_outlined, 'Dashboard Overview', 0),
                const Divider(),
                _buildDrawerItem(Icons.agriculture, 'Farmer Management', 1),
                _buildDrawerItem(Icons.spa_outlined, 'Crop Management', 2),
                _buildDrawerItem(Icons.eco_outlined, 'Soil Health', 3),
                _buildDrawerItem(Icons.opacity_outlined, 'Irrigation', 4),
                _buildDrawerItem(Icons.bug_report_outlined, 'Pest Control', 5),
                const Divider(),
                _buildDrawerItem(Icons.science_outlined, 'Research Projects', 6),
                _buildDrawerItem(Icons.support_agent_outlined, 'Advisory System', 7),
                _buildDrawerItem(Icons.task_outlined, 'Task Management', 8),
                _buildDrawerItem(Icons.warning_outlined, 'Alerts', 9),
                const Divider(),
                _buildDrawerItem(Icons.analytics_outlined, 'Analytics', 10),
                _buildDrawerItem(Icons.people_outline, 'User Management', 11),
                _buildDrawerItem(Icons.settings_outlined, 'System Settings', 12),
                const Divider(),
                _buildDrawerItem(Icons.logout, 'Logout', 13),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, int index) {
    return ListTile(
      leading: Icon(icon, color: _selectedIndex == index ? Colors.green[600] : Colors.grey[600]),
      title: Text(
        title,
        style: TextStyle(
          color: _selectedIndex == index ? Colors.green[600] : Colors.grey[800],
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
    return BottomNavigationBar(
      currentIndex: _getBottomNavIndex(),
      onTap: (int index) {
        setState(() {
          _selectedIndex = _getSelectedIndexFromBottom(index);
        });
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Colors.green[600],
      unselectedItemColor: Colors.grey[600],
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), label: 'Overview'),
        BottomNavigationBarItem(icon: Icon(Icons.agriculture), label: 'Farmers'),
        BottomNavigationBarItem(icon: Icon(Icons.science_outlined), label: 'Research'),
        BottomNavigationBarItem(icon: Icon(Icons.analytics_outlined), label: 'Analytics'),
      ],
    );
  }

  int _getBottomNavIndex() {
    switch (_selectedIndex) {
      case 0: return 0;
      case 1: return 1;
      case 6: return 2;
      case 10: return 3;
      default: return 0;
    }
  }

  int _getSelectedIndexFromBottom(int bottomIndex) {
    switch (bottomIndex) {
      case 0: return 0;
      case 1: return 1;
      case 2: return 6;
      case 3: return 10;
      default: return 0;
    }
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardOverview();
      case 1:
        return _buildFarmerManagement();
      case 2:
        return _buildCropManagement();
      case 3:
        return _buildSoilHealth();
      case 4:
        return _buildIrrigationManagement();
      case 5:
        return _buildPestControl();
      case 6:
        return _buildResearchProjects();
      case 7:
        return _buildAdvisorySystem();
      case 8:
        return _buildTaskManagement();
      case 9:
        return _buildAlerts();
      case 10:
        return _buildAnalytics();
      case 11:
        return _buildUserManagement();
      case 12:
        return _buildSystemSettings();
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
        padding: const EdgeInsets.all(16),
        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
            _buildWelcomeCard(),
            const SizedBox(height: 24),
            _buildAdminStatsGrid(),
            const SizedBox(height: 24),
            _buildQuickActions(),
            const SizedBox(height: 24),
            _buildRecentActivities(),
                            ],
                          ),
                        ),
                      );
  }

  Widget _buildWelcomeCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [Colors.green[50]!, Colors.green[100]!],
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
                  const Text(
                    'Welcome, Administrator!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Monitor all farm operations, manage users, and oversee system performance',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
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
          childAspectRatio: 1.2,
          children: [
            _buildStatsCard('Total Farmers', '12', Icons.people, Colors.blue),
            _buildStatsCard('Active Crops', '25', Icons.spa, Colors.green),
            _buildStatsCard('Research Projects', '8', Icons.science, Colors.purple),
            _buildStatsCard('System Alerts', '3', Icons.warning, Colors.orange),
          ],
        );
      },
    );
  }

  Widget _buildStatsCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.1,
          children: [
            _buildActionCard('Manage Farmers', Icons.people, Colors.blue, () => setState(() => _selectedIndex = 1)),
            _buildActionCard('Crop Overview', Icons.spa, Colors.green, () => setState(() => _selectedIndex = 2)),
            _buildActionCard('Research Projects', Icons.science, Colors.purple, () => setState(() => _selectedIndex = 6)),
            _buildActionCard('System Analytics', Icons.analytics, Colors.orange, () => setState(() => _selectedIndex = 10)),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        const Text(
          'Recent Activities',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        StreamBuilder<QuerySnapshot>(
          stream: _firestore.collection('admin_activities').orderBy('timestamp', descending: true).limit(5).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final activities = snapshot.data!.docs;
            if (activities.isEmpty) {
    return Card(
      child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'No recent activities',
                    style: TextStyle(color: Colors.grey[600]),
        ),
      ),
    );
  }

            return Column(
              children: activities.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
    return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green[100],
                      child: Icon(Icons.info, color: Colors.green[600], size: 20),
                    ),
                    title: Text(data['title'] ?? 'Activity'),
                    subtitle: Text(data['description'] ?? ''),
                    trailing: Text(
                      _formatTimestamp(data['timestamp']),
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  // Placeholder methods for different sections
  Widget _buildFarmerManagement() {
    return const Center(child: Text('Farmer Management - Coming Soon'));
  }

  Widget _buildCropManagement() {
    return const Center(child: Text('Crop Management - Coming Soon'));
  }

  Widget _buildSoilHealth() {
    return const Center(child: Text('Soil Health - Coming Soon'));
  }

  Widget _buildIrrigationManagement() {
    return const Center(child: Text('Irrigation Management - Coming Soon'));
  }

  Widget _buildPestControl() {
    return const Center(child: Text('Pest Control - Coming Soon'));
  }

  Widget _buildResearchProjects() {
    return const Center(child: Text('Research Projects - Coming Soon'));
  }

  Widget _buildAdvisorySystem() {
    return const Center(child: Text('Advisory System - Coming Soon'));
  }

  Widget _buildTaskManagement() {
    return const Center(child: Text('Task Management - Coming Soon'));
  }

  Widget _buildAlerts() {
    return const Center(child: Text('Alerts - Coming Soon'));
  }

  Widget _buildAnalytics() {
    return const Center(child: Text('Analytics - Coming Soon'));
  }

  Widget _buildUserManagement() {
    return const Center(child: Text('User Management - Coming Soon'));
  }

  Widget _buildSystemSettings() {
    return const Center(child: Text('System Settings - Coming Soon'));
  }

  void _showNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Notifications - Coming Soon')),
    );
  }

  void _showAdminProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Admin Profile - Coming Soon')),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'Now';
    if (timestamp is Timestamp) {
      final now = DateTime.now();
      final time = timestamp.toDate();
      final difference = now.difference(time);
      
      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    }
    return 'Now';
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
}
