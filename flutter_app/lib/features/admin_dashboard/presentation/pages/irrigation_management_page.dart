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
  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'Active', 'Inactive', 'Maintenance'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Irrigation Management'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterDialog(),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsCards(),
          const SizedBox(height: 16),
          _buildFilterChips(),
          Expanded(
            child: _buildIrrigationZonesList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddZoneDialog(context),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Zone'),
      ),
    );
  }

  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('irrigation_zones').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final zones = snapshot.data!.docs;
        final activeZones = zones.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'active').length;
        final totalZones = zones.length;

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard('Total Zones', totalZones.toString(), Icons.opacity, Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Active Zones', activeZones.toString(), Icons.check_circle, Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Water Usage', '2.5L', Icons.water_drop, Colors.cyan),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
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
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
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
                  fontSize: 10,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _filterOptions.map((filter) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(filter),
                selected: _selectedFilter == filter,
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter;
                  });
                },
                selectedColor: Colors.green[100],
                checkmarkColor: Colors.green[600],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildIrrigationZonesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('irrigation_zones').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final zones = snapshot.data!.docs;
        final filteredZones = zones.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'active';
          
          if (_selectedFilter == 'All') return true;
          return _selectedFilter.toLowerCase() == status.toLowerCase();
        }).toList();

        if (filteredZones.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.opacity, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No irrigation zones found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or add a new zone',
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
          padding: const EdgeInsets.all(16),
          itemCount: filteredZones.length,
          itemBuilder: (context, index) {
            final zone = filteredZones[index].data() as Map<String, dynamic>;
            return _buildZoneCard(filteredZones[index].id, zone);
          },
        );
      },
    );
  }

  Widget _buildZoneCard(String zoneId, Map<String, dynamic> zone) {
    final name = zone['name'] ?? 'Unknown Zone';
    final status = zone['status'] ?? 'active';
    final area = zone['area'] ?? 'N/A';
    final waterFlow = zone['waterFlow'] ?? 'N/A';
    final schedule = zone['schedule'] ?? 'N/A';
    final lastIrrigation = zone['lastIrrigation'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.blue[100],
          child: Icon(Icons.opacity, color: Colors.blue[600], size: 24),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(child: Text('Area: $area')),
                Expanded(child: Text('Flow: $waterFlow')),
              ],
            ),
            Text('Schedule: $schedule'),
            if (lastIrrigation != null)
              Text('Last: ${_formatTimestamp(lastIrrigation)}'),
            const SizedBox(height: 8),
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
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleZoneAction(value, zoneId, zone),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'view',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 20),
                  SizedBox(width: 8),
                  Text('View Details'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Delete', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      case 'maintenance':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Zones'),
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

  void _handleZoneAction(String action, String zoneId, Map<String, dynamic> zone) {
    switch (action) {
      case 'edit':
        _showEditZoneDialog(context, zoneId, zone);
        break;
      case 'view':
        _showZoneDetails(context, zoneId, zone);
        break;
      case 'delete':
        _deleteZone(context, zoneId);
        break;
    }
  }

  void _showAddZoneDialog(BuildContext context) {
    final nameController = TextEditingController();
    final areaController = TextEditingController();
    final waterFlowController = TextEditingController();
    final scheduleController = TextEditingController();
    String selectedStatus = 'active';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Irrigation Zone'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Zone Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: areaController,
                decoration: const InputDecoration(
                  labelText: 'Area (hectares)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: waterFlowController,
                decoration: const InputDecoration(
                  labelText: 'Water Flow Rate (L/min)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: scheduleController,
                decoration: const InputDecoration(
                  labelText: 'Irrigation Schedule',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: ['active', 'inactive', 'maintenance'].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedStatus = value!;
                },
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
              if (nameController.text.isNotEmpty) {
                await _addZone({
                  'name': nameController.text,
                  'area': areaController.text,
                  'waterFlow': waterFlowController.text,
                  'schedule': scheduleController.text,
                  'status': selectedStatus,
                  'lastIrrigation': FieldValue.serverTimestamp(),
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add Zone'),
          ),
        ],
      ),
    );
  }

  void _showEditZoneDialog(BuildContext context, String zoneId, Map<String, dynamic> zone) {
    final nameController = TextEditingController(text: zone['name'] ?? '');
    final areaController = TextEditingController(text: zone['area'] ?? '');
    final waterFlowController = TextEditingController(text: zone['waterFlow'] ?? '');
    final scheduleController = TextEditingController(text: zone['schedule'] ?? '');
    String selectedStatus = zone['status'] ?? 'active';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Irrigation Zone'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Zone Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: areaController,
                decoration: const InputDecoration(
                  labelText: 'Area (hectares)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: waterFlowController,
                decoration: const InputDecoration(
                  labelText: 'Water Flow Rate (L/min)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: scheduleController,
                decoration: const InputDecoration(
                  labelText: 'Irrigation Schedule',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: ['active', 'inactive', 'maintenance'].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedStatus = value!;
                },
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
              await _updateZone(zoneId, {
                'name': nameController.text,
                'area': areaController.text,
                'waterFlow': waterFlowController.text,
                'schedule': scheduleController.text,
                'status': selectedStatus,
                'updatedAt': FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showZoneDetails(BuildContext context, String zoneId, Map<String, dynamic> zone) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Zone Details - ${zone['name'] ?? 'Unknown'}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Name', zone['name'] ?? 'N/A'),
            _buildDetailRow('Area', zone['area'] ?? 'N/A'),
            _buildDetailRow('Water Flow', zone['waterFlow'] ?? 'N/A'),
            _buildDetailRow('Schedule', zone['schedule'] ?? 'N/A'),
            _buildDetailRow('Status', (zone['status'] ?? 'active').toUpperCase()),
            if (zone['lastIrrigation'] != null)
              _buildDetailRow('Last Irrigation', _formatTimestamp(zone['lastIrrigation'])),
            if (zone['createdAt'] != null)
              _buildDetailRow('Created', _formatTimestamp(zone['createdAt'])),
          ],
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    if (timestamp is Timestamp) {
      return timestamp.toDate().toString().split(' ')[0];
    }
    return 'N/A';
  }

  Future<void> _addZone(Map<String, dynamic> zoneData) async {
    try {
      await _firestore.collection('irrigation_zones').add(zoneData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Irrigation zone added successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding zone: $e')),
      );
    }
  }

  Future<void> _updateZone(String zoneId, Map<String, dynamic> updateData) async {
    try {
      await _firestore.collection('irrigation_zones').doc(zoneId).update(updateData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Irrigation zone updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating zone: $e')),
      );
    }
  }

  Future<void> _deleteZone(BuildContext context, String zoneId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Irrigation Zone'),
        content: const Text('Are you sure you want to delete this irrigation zone? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestore.collection('irrigation_zones').doc(zoneId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Irrigation zone deleted successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting zone: $e')),
        );
      }
    }
  }
} 