import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SoilHealthPage extends StatefulWidget {
  const SoilHealthPage({super.key});

  @override
  State<SoilHealthPage> createState() => _SoilHealthPageState();
}

class _SoilHealthPageState extends State<SoilHealthPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _selectedFilter = 'All';
  final List<String> _filterOptions = ['All', 'Good', 'Fair', 'Poor'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soil Health'),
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
            child: _buildSoilTestsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSoilTestDialog(context),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Soil Test'),
      ),
    );
  }

  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('soil_tests').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final soilTests = snapshot.data!.docs;
        final goodHealth = soilTests.where((doc) => (doc.data() as Map<String, dynamic>)['healthStatus'] == 'good').length;
        final totalTests = soilTests.length;

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard('Total Tests', totalTests.toString(), Icons.science, Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Good Health', goodHealth.toString(), Icons.check_circle, Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Avg pH', '6.8', Icons.water_drop, Colors.orange),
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

  Widget _buildSoilTestsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('soil_tests').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final soilTests = snapshot.data!.docs;
        final filteredTests = soilTests.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final healthStatus = data['healthStatus'] ?? 'good';
          
          if (_selectedFilter == 'All') return true;
          return _selectedFilter.toLowerCase() == healthStatus.toLowerCase();
        }).toList();

        if (filteredTests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.eco, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No soil tests found',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or add a new soil test',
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
          itemCount: filteredTests.length,
          itemBuilder: (context, index) {
            final soilTest = filteredTests[index].data() as Map<String, dynamic>;
            return _buildSoilTestCard(filteredTests[index].id, soilTest);
          },
        );
      },
    );
  }

  Widget _buildSoilTestCard(String testId, Map<String, dynamic> soilTest) {
    final location = soilTest['location'] ?? 'Unknown Location';
    final phLevel = soilTest['phLevel'] ?? 'N/A';
    final nitrogen = soilTest['nitrogen'] ?? 'N/A';
    final phosphorus = soilTest['phosphorus'] ?? 'N/A';
    final potassium = soilTest['potassium'] ?? 'N/A';
    final healthStatus = soilTest['healthStatus'] ?? 'good';
    final testDate = soilTest['testDate'];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.brown[100],
          child: Icon(Icons.eco, color: Colors.brown[600], size: 24),
        ),
        title: Text(
          location,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Expanded(child: Text('pH: $phLevel')),
                Expanded(child: Text('N: $nitrogen')),
              ],
            ),
            Row(
              children: [
                Expanded(child: Text('P: $phosphorus')),
                Expanded(child: Text('K: $potassium')),
              ],
            ),
            if (testDate != null)
              Text('Tested: ${_formatTimestamp(testDate)}'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getHealthColor(healthStatus).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                healthStatus.toUpperCase(),
                style: TextStyle(
                  color: _getHealthColor(healthStatus),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) => _handleSoilTestAction(value, testId, soilTest),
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

  Color _getHealthColor(String healthStatus) {
    switch (healthStatus.toLowerCase()) {
      case 'good':
        return Colors.green;
      case 'fair':
        return Colors.orange;
      case 'poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Soil Tests'),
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

  void _handleSoilTestAction(String action, String testId, Map<String, dynamic> soilTest) {
    switch (action) {
      case 'edit':
        _showEditSoilTestDialog(context, testId, soilTest);
        break;
      case 'view':
        _showSoilTestDetails(context, testId, soilTest);
        break;
      case 'delete':
        _deleteSoilTest(context, testId);
        break;
    }
  }

  void _showAddSoilTestDialog(BuildContext context) {
    final locationController = TextEditingController();
    final phController = TextEditingController();
    final nitrogenController = TextEditingController();
    final phosphorusController = TextEditingController();
    final potassiumController = TextEditingController();
    String selectedHealthStatus = 'good';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Soil Test'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phController,
                decoration: const InputDecoration(
                  labelText: 'pH Level',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nitrogenController,
                decoration: const InputDecoration(
                  labelText: 'Nitrogen (N)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phosphorusController,
                decoration: const InputDecoration(
                  labelText: 'Phosphorus (P)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: potassiumController,
                decoration: const InputDecoration(
                  labelText: 'Potassium (K)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedHealthStatus,
                decoration: const InputDecoration(
                  labelText: 'Health Status',
                  border: OutlineInputBorder(),
                ),
                items: ['good', 'fair', 'poor'].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedHealthStatus = value!;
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
              if (locationController.text.isNotEmpty) {
                await _addSoilTest({
                  'location': locationController.text,
                  'phLevel': phController.text,
                  'nitrogen': nitrogenController.text,
                  'phosphorus': phosphorusController.text,
                  'potassium': potassiumController.text,
                  'healthStatus': selectedHealthStatus,
                  'testDate': FieldValue.serverTimestamp(),
                  'createdAt': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add Test'),
          ),
        ],
      ),
    );
  }

  void _showEditSoilTestDialog(BuildContext context, String testId, Map<String, dynamic> soilTest) {
    final locationController = TextEditingController(text: soilTest['location'] ?? '');
    final phController = TextEditingController(text: soilTest['phLevel'] ?? '');
    final nitrogenController = TextEditingController(text: soilTest['nitrogen'] ?? '');
    final phosphorusController = TextEditingController(text: soilTest['phosphorus'] ?? '');
    final potassiumController = TextEditingController(text: soilTest['potassium'] ?? '');
    String selectedHealthStatus = soilTest['healthStatus'] ?? 'good';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Soil Test'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phController,
                decoration: const InputDecoration(
                  labelText: 'pH Level',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nitrogenController,
                decoration: const InputDecoration(
                  labelText: 'Nitrogen (N)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: phosphorusController,
                decoration: const InputDecoration(
                  labelText: 'Phosphorus (P)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: potassiumController,
                decoration: const InputDecoration(
                  labelText: 'Potassium (K)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedHealthStatus,
                decoration: const InputDecoration(
                  labelText: 'Health Status',
                  border: OutlineInputBorder(),
                ),
                items: ['good', 'fair', 'poor'].map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.toUpperCase()),
                  );
                }).toList(),
                onChanged: (value) {
                  selectedHealthStatus = value!;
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
              await _updateSoilTest(testId, {
                'location': locationController.text,
                'phLevel': phController.text,
                'nitrogen': nitrogenController.text,
                'phosphorus': phosphorusController.text,
                'potassium': potassiumController.text,
                'healthStatus': selectedHealthStatus,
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

  void _showSoilTestDetails(BuildContext context, String testId, Map<String, dynamic> soilTest) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Soil Test Details - ${soilTest['location'] ?? 'Unknown'}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Location', soilTest['location'] ?? 'N/A'),
            _buildDetailRow('pH Level', soilTest['phLevel'] ?? 'N/A'),
            _buildDetailRow('Nitrogen (N)', soilTest['nitrogen'] ?? 'N/A'),
            _buildDetailRow('Phosphorus (P)', soilTest['phosphorus'] ?? 'N/A'),
            _buildDetailRow('Potassium (K)', soilTest['potassium'] ?? 'N/A'),
            _buildDetailRow('Health Status', (soilTest['healthStatus'] ?? 'good').toUpperCase()),
            if (soilTest['testDate'] != null)
              _buildDetailRow('Test Date', _formatTimestamp(soilTest['testDate'])),
            if (soilTest['createdAt'] != null)
              _buildDetailRow('Created', _formatTimestamp(soilTest['createdAt'])),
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

  Future<void> _addSoilTest(Map<String, dynamic> soilTestData) async {
    try {
      await _firestore.collection('soil_tests').add(soilTestData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Soil test added successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding soil test: $e')),
      );
    }
  }

  Future<void> _updateSoilTest(String testId, Map<String, dynamic> updateData) async {
    try {
      await _firestore.collection('soil_tests').doc(testId).update(updateData);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Soil test updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating soil test: $e')),
      );
    }
  }

  Future<void> _deleteSoilTest(BuildContext context, String testId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Soil Test'),
        content: const Text('Are you sure you want to delete this soil test? This action cannot be undone.'),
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
        await _firestore.collection('soil_tests').doc(testId).delete();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Soil test deleted successfully!')),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting soil test: $e')),
        );
      }
    }
  }
} 