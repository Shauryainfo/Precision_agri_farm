import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class ResearchPage extends StatefulWidget {
  const ResearchPage({super.key});

  @override
  State<ResearchPage> createState() => _ResearchPageState();
}

class _ResearchPageState extends State<ResearchPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _selectedFilter = 'All';
  String _selectedCategory = 'All';

  final List<String> _filterOptions = [
    'All', 
    'Planning', 
    'Active', 
    'In Progress', 
    'On Hold', 
    'Under Review', 
    'Testing', 
    'Completed', 
    'Cancelled', 
    'Delayed', 
    'Critical'
  ];
  final List<String> _categoryOptions = [
    'All',
    'General',
    'Crop Improvement',
    'Soil Science',
    'Pest Management',
    'Technology',
    'Sustainability',
    'Climate Adaptation',
    'Water Management',
    'Organic Farming',
    'Precision Agriculture',
    'Biotechnology'
  ];

  // Enhanced status definitions with colors and descriptions
  final Map<String, Map<String, dynamic>> _statusDefinitions = {
    'planning': {
      'color': Colors.grey,
      'icon': Icons.assignment,
      'description': 'Project is in planning phase',
      'priority': 1,
    },
    'active': {
      'color': Colors.blue,
      'icon': Icons.play_arrow,
      'description': 'Project is actively being worked on',
      'priority': 2,
    },
    'in_progress': {
      'color': Colors.orange,
      'icon': Icons.trending_up,
      'description': 'Project is progressing well',
      'priority': 3,
    },
    'on_hold': {
      'color': Colors.amber,
      'icon': Icons.pause,
      'description': 'Project is temporarily paused',
      'priority': 4,
    },
    'under_review': {
      'color': Colors.purple,
      'icon': Icons.rate_review,
      'description': 'Project is under review',
      'priority': 5,
    },
    'testing': {
      'color': Colors.indigo,
      'icon': Icons.science,
      'description': 'Project is in testing phase',
      'priority': 6,
    },
    'completed': {
      'color': Colors.green,
      'icon': Icons.check_circle,
      'description': 'Project has been completed',
      'priority': 7,
    },
    'cancelled': {
      'color': Colors.red,
      'icon': Icons.cancel,
      'description': 'Project has been cancelled',
      'priority': 8,
    },
    'delayed': {
      'color': Colors.deepOrange,
      'icon': Icons.schedule,
      'description': 'Project is behind schedule',
      'priority': 9,
    },
    'critical': {
      'color': Colors.red[700]!,
      'icon': Icons.warning,
      'description': 'Project requires immediate attention',
      'priority': 10,
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF2E7D32),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          'Research & Development',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        elevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF2E7D32),
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: IconButton(
              icon: const Icon(Icons.filter_list, color: Colors.white, size: 24),
              onPressed: () => _showFilterDialog(),
              tooltip: 'Filter Projects',
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF8F9FA),
        ),
        child: Column(
          children: [
            _buildOverviewCards(),
            const SizedBox(height: 16),
            _buildFilterChips(),
            const SizedBox(height: 8),
            Expanded(
              child: _buildResearchList(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddResearchDialog(context),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add, color: Colors.white, size: 24),
        label: const Text(
          'Add Project',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            FilterChip(
              label: Text(_selectedFilter),
              selected: true,
              onSelected: (selected) => _showFilterDialog(),
            ),
            const SizedBox(width: 8),
            FilterChip(
              label: Text(_selectedCategory),
              selected: true,
              onSelected: (selected) => _showCategoryDialog(),
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _filterOptions.map((filter) {
            return ListTile(
              title: Text(filter),
              leading: Radio<String>(
                value: filter,
                groupValue: _selectedFilter,
                onChanged: (value) {
                  setState(() => _selectedFilter = value!);
                  Navigator.pop(context);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter by Category'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _categoryOptions.map((category) {
            return ListTile(
              title: Text(category),
              leading: Radio<String>(
                value: category,
                groupValue: _selectedCategory,
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                  Navigator.pop(context);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOverviewCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('research_projects').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final projects = snapshot.data!.docs;
        final activeProjects = projects.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'active').length;
        final completedProjects = projects.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'completed').length;
        final totalProjects = projects.length;
        
        // Calculate total funding
        double totalFunding = 0;
        for (var doc in projects) {
          final data = doc.data() as Map<String, dynamic>;
          totalFunding += (data['budget'] ?? 0).toDouble();
        }

        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildOverviewCard('Active Projects', activeProjects.toString(), Icons.science, Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildOverviewCard('Completed', completedProjects.toString(), Icons.check_circle, Colors.green),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildOverviewCard('Total Projects', totalProjects.toString(), Icons.analytics, Colors.purple),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildOverviewCard('Total Funding', '\$${totalFunding.toStringAsFixed(0)}', Icons.attach_money, Colors.orange),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResearchList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('research_projects').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final projects = snapshot.data!.docs;
        final filteredProjects = projects.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'active';
          final category = data['category'] ?? 'General';
          
          if (_selectedFilter != 'All' && _selectedFilter != status) return false;
          if (_selectedCategory != 'All' && _selectedCategory != category) return false;
          return true;
        }).toList();

        if (filteredProjects.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.science, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No research projects found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or add a new project',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: filteredProjects.length,
          itemBuilder: (context, index) {
            final projectData = filteredProjects[index].data() as Map<String, dynamic>;
            return _buildResearchCard(filteredProjects[index].id, projectData);
          },
        );
      },
    );
  }

  Widget _buildResearchCard(String projectId, Map<String, dynamic> projectData) {
    final title = projectData['title'] ?? 'Untitled Project';
    final status = projectData['status'] ?? 'active';
    final category = projectData['category'] ?? 'General';
    final description = projectData['description'] ?? '';
    final progress = projectData['progress'] ?? 0;
    final budget = projectData['budget'] ?? 0;
    final teamSize = projectData['teamSize'] ?? 1;
    final priority = projectData['priority'] ?? 'Medium';
    final createdAt = projectData['createdAt'] as Timestamp?;
    final expectedCompletion = projectData['expectedCompletion'] as Timestamp?;
    final milestones = projectData['milestones'] as List<dynamic>? ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 2,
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
                    color: _getStatusColor(status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getStatusIcon(status),
                    color: _getStatusColor(status),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Category: $category',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getPriorityColor(priority).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              priority,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _getPriorityColor(priority),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: _getStatusColor(status).withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _getStatusIcon(status),
                              size: 14,
                              color: _getStatusColor(status),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              status.replaceAll('_', ' ').toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(status),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleProjectAction(value, projectId, projectData),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'view', child: Text('View Details')),
                    const PopupMenuItem(value: 'status', child: Text('Update Status')),
                    const PopupMenuItem(value: 'status_history', child: Text('Status History')),
                    const PopupMenuItem(value: 'update', child: Text('Update Progress')),
                    const PopupMenuItem(value: 'milestones', child: Text('Manage Milestones')),
                    const PopupMenuItem(value: 'team', child: Text('Manage Team')),
                    const PopupMenuItem(value: 'complete', child: Text('Mark Complete')),
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '$progress%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _getStatusColor(status),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Budget',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '\$${budget.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange[700],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Team Size',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '$teamSize members',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: progress / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(_getStatusColor(status)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (createdAt != null)
                  Expanded(
                    child: Text(
                      'Started: ${_formatDate(createdAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                if (expectedCompletion != null)
                  Expanded(
                    child: Text(
                      'Expected: ${_formatDate(expectedCompletion)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
              ],
            ),
            if (milestones.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Milestones: ${milestones.length}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    return _statusDefinitions[status]?['color'] ?? Colors.grey;
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    return _statusDefinitions[status]?['icon'] ?? Icons.help;
  }

  String _getStatusDescription(String status) {
    return _statusDefinitions[status]?['description'] ?? 'Unknown status';
  }

  int _getStatusPriority(String status) {
    return _statusDefinitions[status]?['priority'] ?? 0;
  }

  List<String> _getAvailableStatuses(String currentStatus) {
    // Define status workflow - what statuses can be changed to from current status
    final Map<String, List<String>> statusWorkflow = {
      'planning': ['active', 'cancelled'],
      'active': ['in_progress', 'on_hold', 'delayed', 'critical', 'cancelled'],
      'in_progress': ['testing', 'under_review', 'on_hold', 'delayed', 'critical'],
      'on_hold': ['active', 'in_progress', 'cancelled'],
      'under_review': ['testing', 'active', 'in_progress', 'completed'],
      'testing': ['under_review', 'completed', 'active', 'in_progress'],
      'completed': ['active', 'in_progress'], // Can be reopened
      'cancelled': ['active', 'planning'], // Can be reactivated
      'delayed': ['active', 'in_progress', 'critical', 'cancelled'],
      'critical': ['active', 'in_progress', 'on_hold', 'cancelled'],
    };
    
    return statusWorkflow[currentStatus] ?? ['active', 'completed', 'cancelled'];
  }

  void _updateProjectStatus(String projectId, Map<String, dynamic> projectData) async {
    final currentStatus = projectData['status'] ?? 'active';
    final availableStatuses = _getAvailableStatuses(currentStatus);
    
    final newStatus = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Project Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Current Status: ${currentStatus.replaceAll('_', ' ').toUpperCase()}'),
            const SizedBox(height: 16),
            const Text('Select New Status:'),
            const SizedBox(height: 8),
            ...availableStatuses.map((status) => ListTile(
              leading: Icon(
                _getStatusIcon(status),
                color: _getStatusColor(status),
              ),
              title: Text(status.replaceAll('_', ' ').toUpperCase()),
              subtitle: Text(_getStatusDescription(status)),
              onTap: () => Navigator.pop(context, status),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (newStatus != null && newStatus != currentStatus) {
      // Add status change to history
      final statusHistory = List<Map<String, dynamic>>.from(projectData['statusHistory'] ?? []);
      statusHistory.add({
        'fromStatus': currentStatus,
        'toStatus': newStatus,
        'changedBy': _auth.currentUser?.uid,
        'changedAt': Timestamp.now(),
        'reason': await _getStatusChangeReason(),
      });

      await _firestore.collection('research_projects').doc(projectId).update({
        'status': newStatus,
        'statusHistory': statusHistory,
        'lastStatusChange': Timestamp.now(),
      });

      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'research',
        'title': 'Status updated: ${projectData['title']}',
        'description': 'Changed from ${currentStatus.replaceAll('_', ' ')} to ${newStatus.replaceAll('_', ' ')}',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Status updated to ${newStatus.replaceAll('_', ' ').toUpperCase()}'),
            backgroundColor: _getStatusColor(newStatus),
          ),
        );
      }
    }
  }

  Future<String> _getStatusChangeReason() async {
    final reasonController = TextEditingController();
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Status Change Reason'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Reason for status change',
            border: OutlineInputBorder(),
            hintText: 'Enter the reason for this status change...',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Skip'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, reasonController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    return result ?? 'No reason provided';
  }

  void _showStatusHistory(String projectId, Map<String, dynamic> projectData) {
    final statusHistory = List<Map<String, dynamic>>.from(projectData['statusHistory'] ?? []);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Status History'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (statusHistory.isEmpty)
                const Text('No status changes recorded')
              else
                ...statusHistory.reversed.map((change) => Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: Icon(
                      _getStatusIcon(change['toStatus']),
                      color: _getStatusColor(change['toStatus']),
                    ),
                    title: Text(
                      '${change['fromStatus'].toString().replaceAll('_', ' ').toUpperCase()} → ${change['toStatus'].toString().replaceAll('_', ' ').toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (change['reason']?.isNotEmpty == true)
                          Text('Reason: ${change['reason']}'),
                        Text(
                          'Changed on: ${_formatDate(change['changedAt'])}',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddResearchDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String title = '';
    String category = 'General';
    String description = '';
    String methodology = '';
    String objectives = '';
    String expectedOutcomes = '';
    String priority = 'Medium';
    String status = 'planning';
    double budget = 0;
    int teamSize = 1;
    DateTime? expectedCompletion;
    List<String> teamMembers = [];
    List<Map<String, dynamic>> milestones = [];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Research Project'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Project Title *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => title = value ?? '',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Category *',
                          border: OutlineInputBorder(),
                        ),
                        value: category,
                        items: _categoryOptions.skip(1).map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (value) => category = value ?? 'General',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        value: priority,
                        items: ['Low', 'Medium', 'High'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (value) => priority = value ?? 'Medium',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Initial Status',
                    border: OutlineInputBorder(),
                  ),
                  value: status,
                  items: ['planning', 'active', 'in_progress'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Row(
                        children: [
                          Icon(
                            _getStatusIcon(value),
                            color: _getStatusColor(value),
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(value.replaceAll('_', ' ').toUpperCase()),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) => status = value ?? 'planning',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                    hintText: 'Brief project description...',
                  ),
                  maxLines: 3,
                  onSaved: (value) => description = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Research Objectives',
                    border: OutlineInputBorder(),
                    hintText: 'What are the main objectives of this research?',
                  ),
                  maxLines: 3,
                  onSaved: (value) => objectives = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Methodology',
                    border: OutlineInputBorder(),
                    hintText: 'Research methods and approach...',
                  ),
                  maxLines: 3,
                  onSaved: (value) => methodology = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Expected Outcomes',
                    border: OutlineInputBorder(),
                    hintText: 'What results do you expect?',
                  ),
                  maxLines: 2,
                  onSaved: (value) => expectedOutcomes = value ?? '',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Budget (\$)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (value) => budget = double.tryParse(value ?? '0') ?? 0,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Team Size',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (value) => teamSize = int.tryParse(value ?? '1') ?? 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Expected Completion'),
                  subtitle: Text(expectedCompletion?.toString().split(' ')[0] ?? 'Select date'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 90)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                    );
                    if (date != null) {
                      setState(() => expectedCompletion = date);
                    }
                  },
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => _showMilestoneDialog(context, milestones),
                  icon: const Icon(Icons.flag),
                  label: const Text('Add Milestones'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                formKey.currentState!.save();
                
                await _firestore.collection('research_projects').add({
                  'title': title,
                  'category': category,
                  'description': description,
                  'objectives': objectives,
                  'methodology': methodology,
                  'expectedOutcomes': expectedOutcomes,
                  'priority': priority,
                  'budget': budget,
                  'teamSize': teamSize,
                  'status': status,
                  'progress': 0,
                  'expectedCompletion': expectedCompletion != null ? Timestamp.fromDate(expectedCompletion!) : null,
                  'milestones': milestones,
                  'teamMembers': teamMembers,
                  'createdBy': _auth.currentUser?.uid,
                  'createdAt': Timestamp.now(),
                });

                // Add activity
                await _firestore.collection('agronomist_activities').add({
                  'type': 'research',
                  'title': 'Added research project: $title',
                  'description': 'Category: $category, Budget: \$${budget.toStringAsFixed(0)}',
                  'status': 'completed',
                  'timestamp': Timestamp.now(),
                  'userId': _auth.currentUser?.uid,
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Research project "$title" added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add Project'),
          ),
        ],
      ),
    );
  }

  void _showMilestoneDialog(BuildContext context, List<Map<String, dynamic>> milestones) {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    DateTime? dueDate;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Milestone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Milestone Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Due Date'),
              subtitle: Text(dueDate?.toString().split(' ')[0] ?? 'Select date'),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now().add(const Duration(days: 30)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) {
                  setState(() => dueDate = date);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                milestones.add({
                  'title': titleController.text,
                  'description': descriptionController.text,
                  'dueDate': dueDate?.toIso8601String(),
                  'completed': false,
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add Milestone'),
          ),
        ],
      ),
    );
  }

  void _handleProjectAction(String action, String projectId, Map<String, dynamic> projectData) async {
    switch (action) {
      case 'view':
        _showProjectDetails(projectId, projectData);
        break;
      case 'status':
        _updateProjectStatus(projectId, projectData);
        break;
      case 'status_history':
        _showStatusHistory(projectId, projectData);
        break;
      case 'update':
        _updateProgress(projectId, projectData);
        break;
      case 'milestones':
        _manageMilestones(projectId, projectData);
        break;
      case 'team':
        _manageTeam(projectId, projectData);
        break;
      case 'complete':
        _completeProject(projectId, projectData);
        break;
      case 'edit':
        _showEditProjectDialog(context, projectId, projectData);
        break;
      case 'delete':
        _deleteProject(projectId, projectData['title']);
        break;
    }
  }

  void _showProjectDetails(String projectId, Map<String, dynamic> projectData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(projectData['title'] ?? 'Project Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Category', projectData['category'] ?? 'N/A'),
              _buildDetailRow('Status', projectData['status'] ?? 'N/A'),
              _buildDetailRow('Priority', projectData['priority'] ?? 'N/A'),
              _buildDetailRow('Progress', '${projectData['progress'] ?? 0}%'),
              _buildDetailRow('Budget', '\$${(projectData['budget'] ?? 0).toStringAsFixed(0)}'),
              _buildDetailRow('Team Size', '${projectData['teamSize'] ?? 1} members'),
              if (projectData['objectives']?.isNotEmpty == true)
                _buildDetailRow('Objectives', projectData['objectives']),
              if (projectData['methodology']?.isNotEmpty == true)
                _buildDetailRow('Methodology', projectData['methodology']),
              if (projectData['expectedOutcomes']?.isNotEmpty == true)
                _buildDetailRow('Expected Outcomes', projectData['expectedOutcomes']),
              if (projectData['description']?.isNotEmpty == true)
                _buildDetailRow('Description', projectData['description']),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          const Divider(),
        ],
      ),
    );
  }

  void _manageMilestones(String projectId, Map<String, dynamic> projectData) {
    List<Map<String, dynamic>> milestones = List<Map<String, dynamic>>.from(projectData['milestones'] ?? []);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Milestones'),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...milestones.map((milestone) => ListTile(
                title: Text(milestone['title'] ?? ''),
                subtitle: Text(milestone['description'] ?? ''),
                trailing: Checkbox(
                  value: milestone['completed'] ?? false,
                  onChanged: (value) {
                    milestone['completed'] = value;
                    setState(() {});
                  },
                ),
              )),
              ElevatedButton(
                onPressed: () => _showMilestoneDialog(context, milestones),
                child: const Text('Add New Milestone'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestore.collection('research_projects').doc(projectId).update({
                'milestones': milestones,
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _manageTeam(String projectId, Map<String, dynamic> projectData) {
    List<String> teamMembers = List<String>.from(projectData['teamMembers'] ?? []);
    final memberController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Manage Team'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: memberController,
                    decoration: const InputDecoration(
                      labelText: 'Team Member Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    if (memberController.text.isNotEmpty) {
                      teamMembers.add(memberController.text);
                      memberController.clear();
                      setState(() {});
                    }
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...teamMembers.map((member) => ListTile(
              title: Text(member),
              trailing: IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () {
                  teamMembers.remove(member);
                  setState(() {});
                },
              ),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestore.collection('research_projects').doc(projectId).update({
                'teamMembers': teamMembers,
                'teamSize': teamMembers.length + 1, // +1 for project lead
              });
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _updateProgress(String projectId, Map<String, dynamic> projectData) async {
    final progressController = TextEditingController(text: (projectData['progress'] ?? 0).toString());
    
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Progress'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Update progress for "${projectData['title']}"'),
            const SizedBox(height: 16),
            TextField(
              controller: progressController,
              decoration: const InputDecoration(
                labelText: 'Progress (%)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final progress = int.tryParse(progressController.text) ?? 0;
              if (progress >= 0 && progress <= 100) {
                Navigator.pop(context, progress);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _firestore.collection('research_projects').doc(projectId).update({
        'progress': result,
      });

      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'research',
        'title': 'Updated progress: ${projectData['title']}',
        'description': 'Progress: $result%',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Progress updated to $result% for "${projectData['title']}"')),
        );
      }
    }
  }

  void _completeProject(String projectId, Map<String, dynamic> projectData) async {
    await _firestore.collection('research_projects').doc(projectId).update({
      'status': 'completed',
      'progress': 100,
      'completedAt': Timestamp.now(),
    });

    // Add activity
    await _firestore.collection('agronomist_activities').add({
      'type': 'research',
      'title': 'Completed research project: ${projectData['title']}',
      'description': 'Project marked as completed',
      'status': 'completed',
      'timestamp': Timestamp.now(),
      'userId': _auth.currentUser?.uid,
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Research project "${projectData['title']}" completed!')),
      );
    }
  }

  void _showEditProjectDialog(BuildContext context, String projectId, Map<String, dynamic> projectData) {
    // Implementation for editing project
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon!')),
    );
  }

  void _deleteProject(String projectId, String projectTitle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Research Project'),
        content: Text('Are you sure you want to delete "$projectTitle"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _firestore.collection('research_projects').doc(projectId).delete();
      
      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'research',
        'title': 'Deleted research project: $projectTitle',
        'description': 'Removed project from records',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Research project "$projectTitle" deleted successfully!')),
        );
      }
    }
  }
} 