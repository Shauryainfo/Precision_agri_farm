import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key});
  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedCategory = 'Crop Disease';
  String _selectedSeverity = 'Medium';
  String _selectedStatus = 'Active';
  bool _isLoading = false;
  String _filterStatus = 'All';

  final List<String> _categories = [
    'Crop Disease',
    'Pest Infestation',
    'Weather Warning',
    'Soil Issues',
    'Irrigation Problem',
    'Equipment Failure',
    'Market Alert',
    'Safety Issue',
    'Environmental',
    'Regulatory',
    'General'
  ];

  final List<String> _severities = ['Low', 'Medium', 'High', 'Critical'];
  final List<String> _statuses = ['Active', 'Resolved', 'False Alarm'];
  final List<String> _filterOptions = ['All', 'Active', 'Resolved', 'Critical'];

  void _addAlert() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final location = _locationController.text.trim();
    
    if (title.isNotEmpty) {
      setState(() => _isLoading = true);
      try {
        await _firestore.collection('alerts').add({
          'title': title,
          'description': description,
          'category': _selectedCategory,
          'severity': _selectedSeverity,
          'status': _selectedStatus,
          'location': location,
          'timestamp': FieldValue.serverTimestamp(),
          'resolvedAt': null,
          'acknowledgedBy': null,
        });
        
        _titleController.clear();
        _descriptionController.clear();
        _locationController.clear();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Alert created successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create alert: $e')),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  void _updateAlertStatus(String alertId, String status) async {
    try {
      await _firestore.collection('alerts').doc(alertId).update({
        'status': status,
        'resolvedAt': status == 'Resolved' ? FieldValue.serverTimestamp() : null,
        'acknowledgedBy': 'Agronomist',
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update alert: $e')),
      );
    }
  }

  void _deleteAlert(String alertId) async {
    try {
      await _firestore.collection('alerts').doc(alertId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alert deleted successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete alert: $e')),
      );
    }
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return Colors.red;
      case 'high':
        return Colors.orange;
      case 'medium':
        return Colors.yellow[700]!;
      case 'low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'resolved':
        return Colors.green;
      case 'active':
        return Colors.red;
      case 'false_alarm':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'crop disease':
        return Icons.bug_report;
      case 'pest infestation':
        return Icons.pest_control;
      case 'weather warning':
        return Icons.wb_sunny;
      case 'soil issues':
        return Icons.eco;
      case 'irrigation problem':
        return Icons.opacity;
      case 'equipment failure':
        return Icons.build;
      case 'market alert':
        return Icons.trending_up;
      case 'safety issue':
        return Icons.warning;
      case 'environmental':
        return Icons.nature;
      case 'regulatory':
        return Icons.gavel;
      default:
        return Icons.notification_important;
    }
  }

  void _showAddAlertDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Alert'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Alert Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(value: category, child: Text(category));
                }).toList(),
                onChanged: (value) => setState(() => _selectedCategory = value!),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedSeverity,
                      decoration: const InputDecoration(
                        labelText: 'Severity',
                        border: OutlineInputBorder(),
                      ),
                      items: _severities.map((severity) {
                        return DropdownMenuItem(value: severity, child: Text(severity));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedSeverity = value!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedStatus,
                      decoration: const InputDecoration(
                        labelText: 'Status',
                        border: OutlineInputBorder(),
                      ),
                      items: _statuses.map((status) {
                        return DropdownMenuItem(value: status, child: Text(status));
                      }).toList(),
                      onChanged: (value) => setState(() => _selectedStatus = value!),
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
            onPressed: _isLoading ? null : () {
              _addAlert();
              Navigator.pop(context);
            },
            child: _isLoading 
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator())
                : const Text('Create Alert'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alert Management'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => setState(() => _filterStatus = value),
            itemBuilder: (context) => _filterOptions.map((status) {
              return PopupMenuItem(value: status, child: Text(status));
            }).toList(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.filter_list),
                  const SizedBox(width: 4),
                  Text(_filterStatus),
                ],
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('alerts').orderBy('timestamp', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  const Text('Please check your Firebase configuration'),
                ],
              ),
            );
          }
          
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          
          final docs = snapshot.data!.docs;
          final filteredDocs = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'Active';
            final severity = data['severity'] ?? 'Medium';
            
            if (_filterStatus == 'All') return true;
            if (_filterStatus == 'Critical') return severity == 'Critical';
            return status == _filterStatus;
          }).toList();
          
          if (filteredDocs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No alerts found'),
                  Text('Create a new alert to get started'),
                ],
              ),
            );
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              final data = filteredDocs[index].data() as Map<String, dynamic>;
              final alertId = filteredDocs[index].id;
              final title = data['title'] ?? '';
              final description = data['description'] ?? '';
              final category = data['category'] ?? 'General';
              final severity = data['severity'] ?? 'Medium';
              final status = data['status'] ?? 'Active';
              final location = data['location'] ?? '';
              final timestamp = data['timestamp'] as Timestamp?;
              final resolvedAt = data['resolvedAt'] as Timestamp?;
              final acknowledgedBy = data['acknowledgedBy'];
              
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(severity).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _getCategoryIcon(category),
                      color: _getSeverityColor(severity),
                      size: 24,
                    ),
                  ),
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getSeverityColor(severity).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              severity,
                              style: TextStyle(
                                color: _getSeverityColor(severity),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _getStatusColor(status).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: TextStyle(
                                color: _getStatusColor(status),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      if (description.isNotEmpty) ...[
                        Text(description),
                        const SizedBox(height: 8),
                      ],
                      Text('Category: $category'),
                      if (location.isNotEmpty) Text('Location: $location'),
                      if (acknowledgedBy != null) Text('Acknowledged by: $acknowledgedBy'),
                      if (timestamp != null)
                        Text(
                          'Created: ${timestamp.toDate().toString().substring(0, 19)}',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      if (resolvedAt != null)
                        Text(
                          'Resolved: ${resolvedAt.toDate().toString().substring(0, 19)}',
                          style: TextStyle(color: Colors.green[600], fontSize: 12),
                        ),
                    ],
                  ),
                  trailing: status != 'Resolved' ? PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'acknowledge':
                          _updateAlertStatus(alertId, 'Active');
                          break;
                        case 'resolve':
                          _updateAlertStatus(alertId, 'Resolved');
                          break;
                        case 'false_alarm':
                          _updateAlertStatus(alertId, 'False Alarm');
                          break;
                        case 'delete':
                          _deleteAlert(alertId);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'acknowledge',
                        child: Text('Acknowledge'),
                      ),
                      const PopupMenuItem(
                        value: 'resolve',
                        child: Text('Mark Resolved'),
                      ),
                      const PopupMenuItem(
                        value: 'false_alarm',
                        child: Text('Mark False Alarm'),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Alert'),
                      ),
                    ],
                  ) : null,
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddAlertDialog,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_alert),
      ),
    );
  }
}