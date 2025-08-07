import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CropManagementPage extends StatefulWidget {
  const CropManagementPage({super.key});

  @override
  State<CropManagementPage> createState() => _CropManagementPageState();
}

class _CropManagementPageState extends State<CropManagementPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'Growing', 'Harvested', 'Planned'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop Management'),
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
            child: _buildCropsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCropDialog(context),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Crop'),
      ),
    );
  }

  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('crops').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final crops = snapshot.data!.docs;
        final growingCrops = crops.where((doc) => (doc.data() as Map<String, dynamic>)['stage'] == 'growing').length;
        final harvestedCrops = crops.where((doc) => (doc.data() as Map<String, dynamic>)['stage'] == 'harvested').length;
        final totalCrops = crops.length;

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard('Total Crops', totalCrops.toString(), Icons.spa, Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Growing', growingCrops.toString(), Icons.trending_up, Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Harvested', harvestedCrops.toString(), Icons.check_circle, Colors.orange),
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

  Widget _buildCropsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('crops').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final crops = snapshot.data!.docs;
        final filteredCrops = crops.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final stage = data['stage'] ?? 'growing';
          
          if (_selectedFilter == 'All') return true;
          return _selectedFilter.toLowerCase() == stage.toLowerCase();
        }).toList();

        if (filteredCrops.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.spa, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No crops found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or add a new crop',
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
          itemCount: filteredCrops.length,
          itemBuilder: (context, index) {
            final crop = filteredCrops[index].data() as Map<String, dynamic>;
            return _buildCropCard(filteredCrops[index].id, crop);
          },
        );
      },
    );
  }

  Widget _buildCropCard(String cropId, Map<String, dynamic> crop) {
    final name = crop['name'] ?? 'Unknown Crop';
    final stage = crop['stage'] ?? 'growing';
    final yield = crop['yield'] ?? 'N/A';
    final area = crop['area'] ?? 'N/A';
    final health = crop['health'] ?? 'N/A';
    final plantedDate = crop['plantedDate'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.green[100],
          child: Icon(Icons.spa, color: Colors.green[600], size: 24),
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
                Expanded(child: Text('Stage: $stage')),
                Expanded(child: Text('Yield: $yield')),
              ],
            ),
            Row(
              children: [
                Expanded(child: Text('Area: $area')),
                Expanded(child: Text('Health: $health')),
              ],
            ),
            if (plantedDate != null)
              Text('Planted: ${_formatTimestamp(plantedDate)}'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStageColor(stage).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                stage.toUpperCase(),
                style: TextStyle(
                  color: _getStageColor(stage),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleCropAction(value, cropId, crop),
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

  Color _getStageColor(String stage) {
    switch (stage.toLowerCase()) {
      case 'growing':
        return Colors.green;
      case 'harvested':
        return Colors.orange;
      case 'planned':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Crops'),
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

  void _handleCropAction(String action, String cropId, Map<String, dynamic> crop) {
    switch (action) {
      case 'edit':
        _showEditCropDialog(context, cropId, crop);
        break;
      case 'view':
        _showCropDetails(context, cropId, crop);
        break;
      case 'delete':
        _deleteCrop(context, cropId);
        break;
    }
  }

  void _showAddCropDialog(BuildContext context) {
    final nameController = TextEditingController();
    final yieldController = TextEditingController();
    final areaController = TextEditingController();
    final healthController = TextEditingController();
    String selectedStage = 'growing';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Crop'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Crop Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: yieldController,
                decoration: const InputDecoration(
                  labelText: 'Expected Yield',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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
                controller: healthController,
                decoration: const InputDecoration(
                  labelText: 'Health Status',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStage,
                decoration: const InputDecoration(
                  labelText: 'Stage',
                  border: OutlineInputBorder(),
                ),
                items: ['growing', 'harvested', 'planned'].map((stage) {
                  return DropdownMenuItem(
                    value: stage,
                    child: Text(stage.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedStage = value!;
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
                await _addCrop({
                  'name': nameController.text,
                  'yield': yieldController.text,
                  'area': areaController.text,
                  'health': healthController.text,
                  'stage': selectedStage,
                  'plantedDate': FieldValue.serverTimestamp(),
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add Crop'),
          ),
        ],
      ),
    );
  }

  void _showEditCropDialog(BuildContext context, String cropId, Map<String, dynamic> crop) {
    final nameController = TextEditingController(text: crop['name'] ?? '');
    final yieldController = TextEditingController(text: crop['yield'] ?? '');
    final areaController = TextEditingController(text: crop['area'] ?? '');
    final healthController = TextEditingController(text: crop['health'] ?? '');
    String selectedStage = crop['stage'] ?? 'growing';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Crop'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Crop Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: yieldController,
                decoration: const InputDecoration(
                  labelText: 'Expected Yield',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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
                controller: healthController,
                decoration: const InputDecoration(
                  labelText: 'Health Status',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedStage,
                decoration: const InputDecoration(
                  labelText: 'Stage',
                  border: OutlineInputBorder(),
                ),
                items: ['growing', 'harvested', 'planned'].map((stage) {
                  return DropdownMenuItem(
                    value: stage,
                    child: Text(stage.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedStage = value!;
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
              await _updateCrop(cropId, {
                'name': nameController.text,
                'yield': yieldController.text,
                'area': areaController.text,
                'health': healthController.text,
                'stage': selectedStage,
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

  void _showCropDetails(BuildContext context, String cropId, Map<String, dynamic> crop) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(crop['name'] ?? 'Crop Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Stage', (crop['stage'] ?? 'growing').toUpperCase()),
            _buildDetailRow('Yield', crop['yield'] ?? 'N/A'),
            _buildDetailRow('Area', crop['area'] ?? 'N/A'),
            _buildDetailRow('Health', crop['health'] ?? 'N/A'),
            if (crop['plantedDate'] != null)
              _buildDetailRow('Planted', _formatTimestamp(crop['plantedDate'])),
            if (crop['createdAt'] != null)
              _buildDetailRow('Created', _formatTimestamp(crop['createdAt'])),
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
            width: 80,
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

  Future<void> _addCrop(Map<String, dynamic> cropData) async {
    try {
      await _firestore.collection('crops').add(cropData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crop added successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding crop: $e')),
      );
    }
  }

  Future<void> _updateCrop(String cropId, Map<String, dynamic> updateData) async {
    try {
      await _firestore.collection('crops').doc(cropId).update(updateData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Crop updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating crop: $e')),
      );
    }
  }

  Future<void> _deleteCrop(BuildContext context, String cropId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Crop'),
        content: const Text('Are you sure you want to delete this crop? This action cannot be undone.'),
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
        await _firestore.collection('crops').doc(cropId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Crop deleted successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting crop: $e')),
        );
      }
    }
  }
} 