import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';

class ResearchProjectsPage extends StatefulWidget {
  const ResearchProjectsPage({Key? key}) : super(key: key);

  @override
  State<ResearchProjectsPage> createState() => _ResearchProjectsPageState();
}

class _ResearchProjectsPageState extends State<ResearchProjectsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String _selectedFilter = 'All';
  final List<String> _filterOptions = [
    'All',
    'Active',
    'Completed',
    'On Hold',
    'Planning',
    'In Progress',
    'Review',
    'Published',
    'Archived',
    'Cancelled',
    'Delayed'
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text('My Research Projects'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsCards(),
          _buildFilterChips(),
          Expanded(child: _buildProjectsList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addProject,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Project'),
      ),
    );
  }

  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('research_projects')
          .where('createdBy', isEqualTo: _auth.currentUser?.uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final projects = snapshot.data!.docs;
        final totalProjects = projects.length;
        final activeProjects = projects.where((doc) => doc['status'] == 'Active').length;
        final completedProjects = projects.where((doc) => doc['status'] == 'Completed').length;
        final totalBudget = projects.fold<double>(0, (sum, doc) => sum + (doc['budget'] ?? 0));

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Projects',
                  totalProjects.toString(),
                  Icons.science,
                  const Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Active',
                  activeProjects.toString(),
                  Icons.play_circle,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Completed',
                  completedProjects.toString(),
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Total Budget',
                  '\$${totalBudget.toStringAsFixed(1)}M',
                  Icons.attach_money,
                  Colors.orange,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDarkMode ? Colors.black.withOpacity(0.3) : Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 2),
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filterOptions.length,
        itemBuilder: (context, index) {
          final filter = _filterOptions[index];
          final isSelected = _selectedFilter == filter;
          
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[200],
              selectedColor: const Color(0xFF2E7D32).withOpacity(0.2),
              labelStyle: TextStyle(
                color: isSelected ? const Color(0xFF2E7D32) : Theme.of(context).textTheme.bodyMedium?.color,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProjectsList() {
    Query query = _firestore.collection('research_projects')
        .where('createdBy', isEqualTo: _auth.currentUser?.uid);
    
    if (_selectedFilter != 'All') {
      query = query.where('status', isEqualTo: _selectedFilter);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final projects = snapshot.data!.docs;
        
        if (projects.isEmpty) {
          final themeProvider = Provider.of<ThemeProvider>(context);
          final isDarkMode = themeProvider.isDarkModeActive(context);
          
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.science_outlined,
                  size: 64,
                  color: isDarkMode ? Colors.grey[600] : Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'No research projects found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Theme.of(context).textTheme.titleLarge?.color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add your first research project to get started',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: projects.length,
          itemBuilder: (context, index) {
            final project = projects[index].data() as Map<String, dynamic>;
            final projectId = projects[index].id;
            
            return _buildProjectCard(project, projectId);
          },
        );
      },
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project, String projectId) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    final title = project['title'] ?? 'Untitled Project';
    final status = project['status'] ?? 'Unknown';
    final category = project['category'] ?? 'General';
    final budget = project['budget'] ?? 0.0;
    final teamSize = project['teamSize'] ?? 0;
    final startDate = project['startDate'] != null 
        ? (project['startDate'] as Timestamp).toDate() 
        : null;
    final endDate = project['endDate'] != null 
        ? (project['endDate'] as Timestamp).toDate() 
        : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                                 Expanded(
                   child: Text(
                     title,
                     style: TextStyle(
                       fontSize: 18,
                       fontWeight: FontWeight.w800,
                       color: Theme.of(context).textTheme.titleLarge?.color,
                     ),
                   ),
                 ),
                _buildStatusChip(status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildInfoItem(Icons.category, category),
                const SizedBox(width: 16),
                _buildInfoItem(Icons.attach_money, '\$${budget.toStringAsFixed(1)}M'),
                const SizedBox(width: 16),
                _buildInfoItem(Icons.people, '$teamSize members'),
              ],
            ),
            if (startDate != null || endDate != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  if (startDate != null) ...[
                    _buildInfoItem(Icons.calendar_today, 'Start: ${_formatDate(startDate)}'),
                    const SizedBox(width: 16),
                  ],
                  if (endDate != null)
                    _buildInfoItem(Icons.event, 'End: ${_formatDate(endDate)}'),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                                 TextButton(
                   onPressed: () => _showProjectDetails(project, projectId),
                   child: Text(
                     'View Details',
                     style: TextStyle(fontWeight: FontWeight.w600),
                   ),
                 ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleProjectAction(value, project, projectId),
                  itemBuilder: (context) => [
                                         PopupMenuItem(
                       value: 'edit',
                       child: Row(
                         children: [
                           Icon(Icons.edit, size: 18),
                           SizedBox(width: 8),
                           Text(
                             'Edit',
                             style: TextStyle(fontWeight: FontWeight.w600),
                           ),
                         ],
                       ),
                     ),
                     PopupMenuItem(
                       value: 'delete',
                       child: Row(
                         children: [
                           Icon(Icons.delete, size: 18),
                           SizedBox(width: 8),
                           Text(
                             'Delete',
                             style: TextStyle(fontWeight: FontWeight.w600),
                           ),
                         ],
                       ),
                     ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    IconData icon;
    
    switch (status.toLowerCase()) {
      case 'active':
        color = Colors.green;
        icon = Icons.play_circle;
        break;
      case 'completed':
        color = Colors.blue;
        icon = Icons.check_circle;
        break;
      case 'on hold':
        color = Colors.orange;
        icon = Icons.pause_circle;
        break;
      case 'planning':
        color = Colors.purple;
        icon = Icons.assignment;
        break;
      case 'in progress':
        color = Colors.blue;
        icon = Icons.trending_up;
        break;
      case 'review':
        color = Colors.amber;
        icon = Icons.rate_review;
        break;
      case 'published':
        color = Colors.green;
        icon = Icons.published_with_changes;
        break;
      case 'archived':
        color = Colors.grey;
        icon = Icons.archive;
        break;
      case 'cancelled':
        color = Colors.red;
        icon = Icons.cancel;
        break;
      case 'delayed':
        color = Colors.red;
        icon = Icons.schedule;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            status,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showFilterDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text('Filter Projects'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _filterOptions.map((filter) => ListTile(
            title: Text(filter),
            leading: Radio<String>(
              value: filter,
              groupValue: _selectedFilter,
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
                Navigator.pop(context);
              },
            ),
          )).toList(),
        ),
      ),
    );
  }

  void _addProject() {
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final categoryController = TextEditingController();
    final budgetController = TextEditingController();
    final teamSizeController = TextEditingController();
    String selectedStatus = 'Planning';
    DateTime? startDate;
    DateTime? endDate;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final themeProvider = Provider.of<ThemeProvider>(context);
          final isDarkMode = themeProvider.isDarkModeActive(context);

          return AlertDialog(
            backgroundColor: isDarkMode ? const Color(0xFF1E1E1E) : Colors
                .white,
            title: Text('Add Research Project'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(
                      labelText: 'Project Title',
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
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: budgetController,
                          decoration: const InputDecoration(
                            labelText: 'Budget (Million \$)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: teamSizeController,
                          decoration: const InputDecoration(
                            labelText: 'Team Size',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: _filterOptions.skip(1).map((status) =>
                        DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        )).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ListTile(
                          title: const Text('Start Date'),
                          subtitle: Text(startDate != null
                              ? _formatDate(startDate!)
                              : 'Not set'),
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (date != null) {
                              setState(() {
                                startDate = date;
                              });
                            }
                          },
                        ),
                      ),
                      Expanded(
                        child: ListTile(
                          title: const Text('End Date'),
                          subtitle: Text(endDate != null
                              ? _formatDate(endDate!)
                              : 'Not set'),
                          onTap: () async {
                            final date = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2030),
                            );
                            if (date != null) {
                              setState(() {
                                endDate = date;
                              });
                            }
                          },
                        ),
                      ),
                    ],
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
                  if (titleController.text.isNotEmpty) {
                    try {
                      await _firestore.collection('research_projects').add({
                        'title': titleController.text,
                        'description': descriptionController.text,
                        'category': categoryController.text,
                        'budget': double.tryParse(budgetController.text) ?? 0.0,
                        'teamSize': int.tryParse(teamSizeController.text) ?? 0,
                        'status': selectedStatus,
                        'startDate': startDate != null ? Timestamp.fromDate(
                            startDate!) : null,
                        'endDate': endDate != null ? Timestamp.fromDate(
                            endDate!) : null,
                        'createdAt': Timestamp.now(),
                        'createdBy': _auth.currentUser?.uid,
                      });

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text(
                            'Research project added successfully')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error adding project: $e')),
                      );
                    }
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        }
        ),
    );
  }

  void _showProjectDetails(Map<String, dynamic> project, String projectId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(project['title'] ?? 'Project Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailItem('Description', project['description'] ?? 'No description'),
              _buildDetailItem('Category', project['category'] ?? 'General'),
              _buildDetailItem('Status', project['status'] ?? 'Unknown'),
              _buildDetailItem('Budget', '\$${(project['budget'] ?? 0.0).toStringAsFixed(1)}M'),
              _buildDetailItem('Team Size', '${project['teamSize'] ?? 0} members'),
              if (project['startDate'] != null)
                _buildDetailItem('Start Date', _formatDate((project['startDate'] as Timestamp).toDate())),
              if (project['endDate'] != null)
                _buildDetailItem('End Date', _formatDate((project['endDate'] as Timestamp).toDate())),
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

  Widget _buildDetailItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.grey),
          ),
          const Divider(),
        ],
      ),
    );
  }

  void _handleProjectAction(String action, Map<String, dynamic> project, String projectId) {
    switch (action) {
      case 'edit':
        _editProject(project, projectId);
        break;
      case 'delete':
        _deleteProject(projectId);
        break;
    }
  }

  void _editProject(Map<String, dynamic> project, String projectId) {
    final titleController = TextEditingController(text: project['title'] ?? '');
    final descriptionController = TextEditingController(text: project['description'] ?? '');
    final categoryController = TextEditingController(text: project['category'] ?? '');
    final budgetController = TextEditingController(text: (project['budget'] ?? 0.0).toString());
    final teamSizeController = TextEditingController(text: (project['teamSize'] ?? 0).toString());
    String selectedStatus = project['status'] ?? 'Planning';
    DateTime? startDate = project['startDate'] != null 
        ? (project['startDate'] as Timestamp).toDate() 
        : null;
    DateTime? endDate = project['endDate'] != null 
        ? (project['endDate'] as Timestamp).toDate() 
        : null;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Edit Research Project'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Project Title',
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
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: budgetController,
                        decoration: const InputDecoration(
                          labelText: 'Budget (Million \$)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: teamSizeController,
                        decoration: const InputDecoration(
                          labelText: 'Team Size',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedStatus,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                  ),
                  items: _filterOptions.skip(1).map((status) => DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  )).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedStatus = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ListTile(
                        title: const Text('Start Date'),
                        subtitle: Text(startDate != null ? _formatDate(startDate!) : 'Not set'),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: startDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) {
                            setState(() {
                              startDate = date;
                            });
                          }
                        },
                      ),
                    ),
                    Expanded(
                      child: ListTile(
                        title: const Text('End Date'),
                        subtitle: Text(endDate != null ? _formatDate(endDate!) : 'Not set'),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: context,
                            initialDate: endDate ?? DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (date != null) {
                            setState(() {
                              endDate = date;
                            });
                          }
                        },
                      ),
                    ),
                  ],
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
                if (titleController.text.isNotEmpty) {
                  try {
                    await _firestore.collection('research_projects').doc(projectId).update({
                      'title': titleController.text,
                      'description': descriptionController.text,
                      'category': categoryController.text,
                      'budget': double.tryParse(budgetController.text) ?? 0.0,
                      'teamSize': int.tryParse(teamSizeController.text) ?? 0,
                      'status': selectedStatus,
                      'startDate': startDate != null ? Timestamp.fromDate(startDate!) : null,
                      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
                      'updatedAt': Timestamp.now(),
                    });

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Research project updated successfully')),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error updating project: $e')),
                    );
                  }
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteProject(String projectId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Project'),
        content: const Text('Are you sure you want to delete this research project?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await _firestore.collection('research_projects').doc(projectId).delete();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Research project deleted successfully')),
                );
              } catch (e) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error deleting project: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
} 