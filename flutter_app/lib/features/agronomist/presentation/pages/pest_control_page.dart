import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PestControlPage extends StatefulWidget {
  const PestControlPage({super.key});

  @override
  State<PestControlPage> createState() => _PestControlPageState();
}

class _PestControlPageState extends State<PestControlPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Pest Control',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildOverviewCards(),
          Expanded(
            child: _buildPestAlertsList(),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.red.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddPestAlertDialog(context),
          backgroundColor: Colors.red[600],
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add, color: Colors.white, size: 24),
          label: const Text(
            'Add Alert',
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
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildOverviewCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('pest_alerts').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final alerts = snapshot.data!.docs;
        final activeAlerts = alerts.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'active').length;
        final resolvedAlerts = alerts.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'resolved').length;
        final criticalAlerts = alerts.where((doc) => (doc.data() as Map<String, dynamic>)['severity'] == 'critical').length;

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildOverviewCard('Active Alerts', activeAlerts.toString(), Icons.bug_report, Colors.red),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard('Resolved', resolvedAlerts.toString(), Icons.check_circle, Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard('Critical', criticalAlerts.toString(), Icons.warning, Colors.orange),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPestAlertsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('pest_alerts').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final alerts = snapshot.data!.docs;
        if (alerts.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.bug_report, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No pest alerts',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first alert',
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
          itemCount: alerts.length,
          itemBuilder: (context, index) {
            final alertData = alerts[index].data() as Map<String, dynamic>;
            return _buildPestAlertCard(alerts[index].id, alertData);
          },
        );
      },
    );
  }

  Widget _buildPestAlertCard(String alertId, Map<String, dynamic> alertData) {
    final pestType = alertData['pestType'] ?? 'Unknown Pest';
    final severity = alertData['severity'] ?? 'low';
    final status = alertData['status'] ?? 'active';
    final fieldName = alertData['fieldName'] ?? 'Unknown Field';
    final description = alertData['description'] ?? '';
    final createdAt = alertData['createdAt'] as Timestamp?;
    final treatment = alertData['treatment'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getSeverityColor(severity).withOpacity(0.3),
            width: 1,
          ),
        ),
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
                      color: _getSeverityColor(severity).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _getPestIcon(pestType),
                      color: _getSeverityColor(severity),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pestType,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Field: $fieldName',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) => _handleAlertAction(value, alertId, alertData),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'resolve', child: Text('Mark Resolved')),
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getSeverityColor(severity).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      severity.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _getSeverityColor(severity),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getStatusColor(status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(status),
                      ),
                    ),
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
              if (treatment.isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Treatment Applied:',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                      Text(
                        treatment,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.green[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (createdAt != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Reported: ${_formatDate(createdAt)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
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
      case 'active':
        return Colors.red;
      case 'resolved':
        return Colors.green;
      case 'monitoring':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getPestIcon(String pestType) {
    final type = pestType.toLowerCase();
    if (type.contains('insect')) return Icons.bug_report;
    if (type.contains('disease')) return Icons.sick;
    if (type.contains('weed')) return Icons.grass;
    return Icons.bug_report;
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddPestAlertDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String pestType = '';
    String fieldName = '';
    String severity = 'medium';
    String description = '';
    String cropAffected = '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Pest Alert'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Pest Type',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => pestType = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Field Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => fieldName = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Crop Affected',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) => cropAffected = value ?? '',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Severity',
                    border: OutlineInputBorder(),
                  ),
                  value: severity,
                  items: ['low', 'medium', 'high', 'critical'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value.toUpperCase()),
                    );
                  }).toList(),
                  onChanged: (value) => severity = value ?? 'medium',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  onSaved: (value) => description = value ?? '',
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
                
                await _firestore.collection('pest_alerts').add({
                  'pestType': pestType,
                  'fieldName': fieldName,
                  'cropAffected': cropAffected,
                  'severity': severity,
                  'description': description,
                  'status': 'active',
                  'createdBy': _auth.currentUser?.uid,
                  'createdAt': Timestamp.now(),
                });

                // Add activity
                await _firestore.collection('agronomist_activities').add({
                  'type': 'pest',
                  'title': 'Added pest alert: $pestType',
                  'description': 'Field: $fieldName, Severity: ${severity.toUpperCase()}',
                  'status': 'completed',
                  'timestamp': Timestamp.now(),
                  'userId': _auth.currentUser?.uid,
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Pest alert for "$pestType" added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add Alert'),
          ),
        ],
      ),
    );
  }

  void _handleAlertAction(String action, String alertId, Map<String, dynamic> alertData) async {
    switch (action) {
      case 'resolve':
        _resolveAlert(alertId, alertData);
        break;
      case 'edit':
        _showEditAlertDialog(context, alertId, alertData);
        break;
      case 'delete':
        _deleteAlert(alertId, alertData['pestType']);
        break;
    }
  }

  void _resolveAlert(String alertId, Map<String, dynamic> alertData) async {
    final treatmentController = TextEditingController();
    
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Resolve Pest Alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mark "${alertData['pestType']}" as resolved'),
            const SizedBox(height: 16),
            TextField(
              controller: treatmentController,
              decoration: const InputDecoration(
                labelText: 'Treatment Applied (Optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, treatmentController.text),
            child: const Text('Resolve'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _firestore.collection('pest_alerts').doc(alertId).update({
        'status': 'resolved',
        'treatment': result,
        'resolvedAt': Timestamp.now(),
      });

      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'pest',
        'title': 'Resolved pest alert: ${alertData['pestType']}',
        'description': 'Treatment: ${result.isNotEmpty ? result : 'Not specified'}',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pest alert "${alertData['pestType']}" resolved successfully!')),
        );
      }
    }
  }

  void _showEditAlertDialog(BuildContext context, String alertId, Map<String, dynamic> alertData) {
    // Implementation for editing alert
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon!')),
    );
  }

  void _deleteAlert(String alertId, String pestType) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Pest Alert'),
        content: Text('Are you sure you want to delete the alert for "$pestType"?'),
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
      await _firestore.collection('pest_alerts').doc(alertId).delete();
      
      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'pest',
        'title': 'Deleted pest alert: $pestType',
        'description': 'Removed alert from records',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Pest alert for "$pestType" deleted successfully!')),
        );
      }
    }
  }
} 