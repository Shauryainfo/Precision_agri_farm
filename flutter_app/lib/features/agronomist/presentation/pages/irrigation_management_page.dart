import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class IrrigationManagementPage extends StatefulWidget {
  const IrrigationManagementPage({super.key});

  @override
  State<IrrigationManagementPage> createState() => _IrrigationManagementPageState();
}

class _IrrigationManagementPageState extends State<IrrigationManagementPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Irrigation Management',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildOverviewCards(),
          Expanded(
            child: _buildZonesList(),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddZoneDialog(context),
          backgroundColor: Colors.blue[600],
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add, color: Colors.white, size: 24),
          label: const Text(
            'Add Zone',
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
      stream: _firestore.collection('irrigation_zones').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final zones = snapshot.data!.docs;
        final activeZones = zones.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'active').length;
        final totalWaterUsed = zones.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['waterUsed'] ?? 0);
        });
        final efficiency = zones.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['efficiency'] ?? 0);
        }) / (zones.isEmpty ? 1 : zones.length);

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildOverviewCard('Active Zones', activeZones.toString(), Icons.opacity, Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard('Water Used', '${totalWaterUsed.toStringAsFixed(1)}L', Icons.water_drop, Colors.cyan),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard('Efficiency', '${efficiency.toStringAsFixed(0)}%', Icons.trending_up, Colors.green),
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

  Widget _buildZonesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('irrigation_zones').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final zones = snapshot.data!.docs;
        if (zones.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.opacity, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No irrigation zones',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first zone',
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
          itemCount: zones.length,
          itemBuilder: (context, index) {
            final zoneData = zones[index].data() as Map<String, dynamic>;
            return _buildZoneCard(zones[index].id, zoneData);
          },
        );
      },
    );
  }

  Widget _buildZoneCard(String zoneId, Map<String, dynamic> zoneData) {
    final name = zoneData['name'] ?? 'Unknown Zone';
    final status = zoneData['status'] ?? 'inactive';
    final waterUsed = zoneData['waterUsed'] ?? 0.0;
    final efficiency = zoneData['efficiency'] ?? 0;
    final lastIrrigation = zoneData['lastIrrigation'] as Timestamp?;
    final schedule = zoneData['schedule'] ?? 'Manual';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                        name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Schedule: $schedule',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleZoneAction(value, zoneId, zoneData),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'start', child: Text('Start Irrigation')),
                    const PopupMenuItem(value: 'stop', child: Text('Stop Irrigation')),
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildZoneInfo('Water Used', '${waterUsed.toStringAsFixed(1)}L'),
                ),
                Expanded(
                  child: _buildZoneInfo('Efficiency', '$efficiency%'),
                ),
                Expanded(
                  child: _buildZoneInfo('Status', status.toUpperCase()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: efficiency / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(_getEfficiencyColor(efficiency)),
            ),
            if (lastIrrigation != null) ...[
              const SizedBox(height: 8),
              Text(
                'Last irrigation: ${_formatDate(lastIrrigation)}',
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

  Widget _buildZoneInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'maintenance':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.opacity;
      case 'inactive':
        return Icons.opacity_outlined;
      case 'maintenance':
        return Icons.build;
      default:
        return Icons.help;
    }
  }

  Color _getEfficiencyColor(int efficiency) {
    if (efficiency >= 80) return Colors.green;
    if (efficiency >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddZoneDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String name = '';
    String schedule = 'Manual';
    double area = 0.0;
    String cropType = '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Irrigation Zone'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Zone Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => name = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Crop Type',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) => cropType = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Area (hectares)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.isEmpty == true) return 'Required';
                    if (double.tryParse(value!) == null) return 'Invalid number';
                    return null;
                  },
                  onSaved: (value) => area = double.tryParse(value ?? '0') ?? 0.0,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Schedule',
                    border: OutlineInputBorder(),
                  ),
                  value: schedule,
                  items: ['Manual', 'Daily', 'Weekly', 'Custom'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) => schedule = value ?? 'Manual',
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
                
                await _firestore.collection('irrigation_zones').add({
                  'name': name,
                  'cropType': cropType,
                  'area': area,
                  'schedule': schedule,
                  'status': 'inactive',
                  'waterUsed': 0.0,
                  'efficiency': 85,
                  'createdBy': _auth.currentUser?.uid,
                  'createdAt': Timestamp.now(),
                });

                // Add activity
                await _firestore.collection('agronomist_activities').add({
                  'type': 'irrigation',
                  'title': 'Added irrigation zone: $name',
                  'description': 'Area: ${area.toStringAsFixed(1)} ha, Schedule: $schedule',
                  'status': 'completed',
                  'timestamp': Timestamp.now(),
                  'userId': _auth.currentUser?.uid,
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Irrigation zone "$name" added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add Zone'),
          ),
        ],
      ),
    );
  }

  void _handleZoneAction(String action, String zoneId, Map<String, dynamic> zoneData) async {
    switch (action) {
      case 'start':
        _startIrrigation(zoneId, zoneData);
        break;
      case 'stop':
        _stopIrrigation(zoneId, zoneData);
        break;
      case 'edit':
        _showEditZoneDialog(context, zoneId, zoneData);
        break;
      case 'delete':
        _deleteZone(zoneId, zoneData['name']);
        break;
    }
  }

  void _startIrrigation(String zoneId, Map<String, dynamic> zoneData) async {
    await _firestore.collection('irrigation_zones').doc(zoneId).update({
      'status': 'active',
      'lastIrrigation': Timestamp.now(),
    });

    // Add activity
    await _firestore.collection('agronomist_activities').add({
      'type': 'irrigation',
      'title': 'Started irrigation: ${zoneData['name']}',
      'description': 'Irrigation zone activated',
      'status': 'completed',
      'timestamp': Timestamp.now(),
      'userId': _auth.currentUser?.uid,
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Irrigation started for "${zoneData['name']}"')),
      );
    }
  }

  void _stopIrrigation(String zoneId, Map<String, dynamic> zoneData) async {
    await _firestore.collection('irrigation_zones').doc(zoneId).update({
      'status': 'inactive',
    });

    // Add activity
    await _firestore.collection('agronomist_activities').add({
      'type': 'irrigation',
      'title': 'Stopped irrigation: ${zoneData['name']}',
      'description': 'Irrigation zone deactivated',
      'status': 'completed',
      'timestamp': Timestamp.now(),
      'userId': _auth.currentUser?.uid,
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Irrigation stopped for "${zoneData['name']}"')),
      );
    }
  }

  void _showEditZoneDialog(BuildContext context, String zoneId, Map<String, dynamic> zoneData) {
    // Implementation for editing zone
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon!')),
    );
  }

  void _deleteZone(String zoneId, String zoneName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Irrigation Zone'),
        content: Text('Are you sure you want to delete "$zoneName"?'),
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
      await _firestore.collection('irrigation_zones').doc(zoneId).delete();
      
      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'irrigation',
        'title': 'Deleted irrigation zone: $zoneName',
        'description': 'Removed zone from management system',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Irrigation zone "$zoneName" deleted successfully!')),
        );
      }
    }
  }
} 