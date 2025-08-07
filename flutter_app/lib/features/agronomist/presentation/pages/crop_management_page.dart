import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';

class CropManagementPage extends StatefulWidget {
  const CropManagementPage({super.key});

  @override
  State<CropManagementPage> createState() => _CropManagementPageState();
}

class _CropManagementPageState extends State<CropManagementPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _selectedFilter = 'All';
  String _selectedCategory = 'All';

  final List<String> _filterOptions = ['All', 'Active', 'Growing', 'Flowering', 'Fruiting', 'Harvested', 'Failed'];
  final List<String> _categoryOptions = [
    'All',
    'Grains',
    'Vegetables',
    'Fruits',
    'Pulses',
    'Oil Seeds',
    'Fiber Crops',
    'Sugarcane',
    'Tobacco',
    'Medicinal',
    'Spices',
    'Other'
  ];

  // Enhanced crop status definitions
  final Map<String, Map<String, dynamic>> _statusDefinitions = {
    'active': {
      'color': Colors.green,
      'icon': Icons.spa,
      'description': 'Crop is actively growing',
      'priority': 1,
    },
    'growing': {
      'color': Colors.lightGreen,
      'icon': Icons.trending_up,
      'description': 'Crop is in growth phase',
      'priority': 2,
    },
    'flowering': {
      'color': Colors.purple,
      'icon': Icons.local_florist,
      'description': 'Crop is flowering',
      'priority': 3,
    },
    'fruiting': {
      'color': Colors.orange,
      'icon': Icons.eco,
      'description': 'Crop is fruiting',
      'priority': 4,
    },
    'harvested': {
      'color': Colors.brown,
      'icon': Icons.agriculture,
      'description': 'Crop has been harvested',
      'priority': 5,
    },
    'failed': {
      'color': Colors.red,
      'icon': Icons.error,
      'description': 'Crop has failed',
      'priority': 6,
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Crop Management',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.black87,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black87),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Colors.black87),
            onPressed: () => _showFilterDialog(),
            tooltip: 'Filter Crops',
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatsCards(),
          _buildFilterChips(),
          Expanded(
            child: _buildCropsList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCropDialog(context),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
        elevation: 2,
      ),
    );
  }

  Widget _buildStatsCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('crops').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Container(
            height: 80,
            margin: const EdgeInsets.all(12),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        final crops = snapshot.data!.docs;
        final activeCrops = crops.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'active').length;
        final harvestedCrops = crops.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'harvested').length;
        final totalYield = crops.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['yield'] ?? 0);
        });
        final totalArea = crops.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['area'] ?? 0);
        });

        return Container(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Active Crops',
                      activeCrops.toString(),
                      Icons.spa,
                      const Color(0xFF2E7D32),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatCard(
                      'Harvested',
                      harvestedCrops.toString(),
                      Icons.agriculture,
                      const Color(0xFFFF6B35),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatCard(
                      'Total Yield',
                      '${totalYield.toStringAsFixed(1)}t',
                      Icons.trending_up,
                      const Color(0xFF007BFF),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _buildStatCard(
                'Total Area',
                '${totalArea.toStringAsFixed(1)} ha',
                Icons.landscape,
                const Color(0xFF6F42C1),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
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
              fontSize: 11,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          FilterChip(
            label: Text(_selectedFilter),
            selected: true,
            onSelected: (selected) => _showFilterDialog(),
            backgroundColor: Colors.grey.shade100,
            selectedColor: const Color(0xFF2E7D32),
            labelStyle: TextStyle(
              color: _selectedFilter == 'All' ? Colors.black87 : Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 6),
          FilterChip(
            label: Text(_selectedCategory),
            selected: true,
            onSelected: (selected) => _showCategoryDialog(),
            backgroundColor: Colors.grey.shade100,
            selectedColor: const Color(0xFF007BFF),
            labelStyle: TextStyle(
              color: _selectedCategory == 'All' ? Colors.black87 : Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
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

  Widget _buildCropsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('crops').orderBy('plantedDate', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final crops = snapshot.data!.docs;
        final filteredCrops = crops.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final status = data['status'] ?? 'active';
          final category = data['category'] ?? 'Other';
          
          if (_selectedFilter != 'All' && _selectedFilter.toLowerCase() != status) return false;
          if (_selectedCategory != 'All' && _selectedCategory != category) return false;
          return true;
        }).toList();

        if (filteredCrops.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.spa, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No crops found',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or add a new crop',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: filteredCrops.length,
          itemBuilder: (context, index) {
            final cropData = filteredCrops[index].data() as Map<String, dynamic>;
            return _buildCropCard(filteredCrops[index].id, cropData);
          },
        );
      },
    );
  }

  Widget _buildCropCard(String cropId, Map<String, dynamic> cropData) {
    final name = cropData['name'] ?? 'Unknown Crop';
    final variety = cropData['variety'] ?? '';
    final status = cropData['status'] ?? 'active';
    final category = cropData['category'] ?? 'Other';
    final plantedDate = cropData['plantedDate'] as Timestamp?;
    final expectedHarvest = cropData['expectedHarvest'] as Timestamp?;
    final yield = cropData['yield'] ?? 0.0;
    final area = cropData['area'] ?? 0.0;
    final health = cropData['health'] ?? 100;
    final growthStage = cropData['growthStage'] ?? 'seedling';
    final irrigationNeeded = cropData['irrigationNeeded'] ?? false;
    final pestAlert = cropData['pestAlert'] ?? false;
    final notes = cropData['notes'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _getStatusIcon(status),
                  color: _getStatusColor(status),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (variety.isNotEmpty)
                        Text(
                          variety,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleCropAction(value, cropId, cropData),
                  icon: const Icon(Icons.more_vert, size: 20),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'view', child: Text('View Details')),
                    const PopupMenuItem(value: 'update_status', child: Text('Update Status')),
                    const PopupMenuItem(value: 'update_health', child: Text('Update Health')),
                    const PopupMenuItem(value: 'irrigation', child: Text('Irrigation Status')),
                    const PopupMenuItem(value: 'pest_control', child: Text('Pest Control')),
                    const PopupMenuItem(value: 'notes', child: Text('Add Notes')),
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    if (status == 'active' || status == 'growing' || status == 'flowering' || status == 'fruiting')
                      const PopupMenuItem(value: 'harvest', child: Text('Mark as Harvested')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildCropInfo('Area', '${area.toStringAsFixed(1)} ha'),
                ),
                Expanded(
                  child: _buildCropInfo('Yield', '${yield.toStringAsFixed(1)} t'),
                ),
                Expanded(
                  child: _buildCropInfo('Health', '$health%'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: health / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(_getHealthColor(health)),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (plantedDate != null)
                  Expanded(
                    child: Text(
                      'Planted: ${_formatDate(plantedDate)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                if (expectedHarvest != null)
                  Expanded(
                    child: Text(
                      'Harvest: ${_formatDate(expectedHarvest)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
              ],
            ),
            if (irrigationNeeded || pestAlert) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  if (irrigationNeeded)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        'Irrigation Needed',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.blue[700],
                        ),
                      ),
                    ),
                  if (irrigationNeeded && pestAlert) const SizedBox(width: 6),
                  if (pestAlert)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        'Pest Alert',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.red[700],
                        ),
                      ),
                    ),
                ],
              ),
            ],
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                notes,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCropInfo(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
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

  Widget _buildCropStatItem(String label, String value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getDaysPlanted(Timestamp? plantedDate) {
    if (plantedDate == null) return 0;
    final now = DateTime.now();
    final planted = plantedDate.toDate();
    return now.difference(planted).inDays;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'harvested':
        return Colors.orange;
      case 'failed':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.spa;
      case 'harvested':
        return Icons.agriculture;
      case 'failed':
        return Icons.error;
      default:
        return Icons.help;
    }
  }

  Color _getHealthColor(int health) {
    if (health >= 80) return Colors.green;
    if (health >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddCropDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String name = '';
    String variety = '';
    double area = 0.0;
    DateTime? plantedDate;
    DateTime? expectedHarvest;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Crop'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Crop Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => name = value ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Variety',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) => variety = value ?? '',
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
                ListTile(
                  title: const Text('Planted Date'),
                  subtitle: Text(plantedDate?.toString().split(' ')[0] ?? 'Select date'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => plantedDate = date);
                    }
                  },
                ),
                ListTile(
                  title: const Text('Expected Harvest'),
                  subtitle: Text(expectedHarvest?.toString().split(' ')[0] ?? 'Select date'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now().add(const Duration(days: 90)),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => expectedHarvest = date);
                    }
                  },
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
                
                await _firestore.collection('crops').add({
                  'name': name,
                  'variety': variety,
                  'area': area,
                  'status': 'active',
                  'health': 100,
                  'yield': 0.0,
                  'plantedDate': plantedDate != null ? Timestamp.fromDate(plantedDate!) : Timestamp.now(),
                  'expectedHarvest': expectedHarvest != null ? Timestamp.fromDate(expectedHarvest!) : null,
                  'createdBy': _auth.currentUser?.uid,
                  'createdAt': Timestamp.now(),
                });

                // Add activity
                await _firestore.collection('agronomist_activities').add({
                  'type': 'crop',
                  'title': 'Added new crop: $name',
                  'description': 'Planted $name variety on ${area.toStringAsFixed(1)} hectares',
                  'status': 'completed',
                  'timestamp': Timestamp.now(),
                  'userId': _auth.currentUser?.uid,
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Crop "$name" added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add Crop'),
          ),
        ],
      ),
    );
  }

  void _handleCropAction(String action, String cropId, Map<String, dynamic> cropData) async {
    switch (action) {
      case 'view':
        _showCropDetailsDialog(cropId, cropData);
        break;
      case 'update_status':
        _showUpdateStatusDialog(cropId, cropData);
        break;
      case 'update_health':
        _showUpdateHealthDialog(cropId, cropData);
        break;
      case 'irrigation':
        _showIrrigationStatusDialog(cropId, cropData);
        break;
      case 'pest_control':
        _showPestControlDialog(cropId, cropData);
        break;
      case 'notes':
        _showAddNotesDialog(cropId, cropData);
        break;
      case 'edit':
        _showEditCropDialog(context, cropId, cropData);
        break;
      case 'delete':
        _deleteCrop(cropId, cropData['name']);
        break;
      case 'harvest':
        _harvestCrop(cropId, cropData);
        break;
    }
  }

  void _showCropDetailsDialog(String cropId, Map<String, dynamic> cropData) {
    final name = cropData['name'] ?? 'Unknown Crop';
    final variety = cropData['variety'] ?? '';
    final status = cropData['status'] ?? 'active';
    final category = cropData['category'] ?? 'Other';
    final plantedDate = cropData['plantedDate'] as Timestamp?;
    final expectedHarvest = cropData['expectedHarvest'] as Timestamp?;
    final yield = cropData['yield'] ?? 0.0;
    final area = cropData['area'] ?? 0.0;
    final health = cropData['health'] ?? 100;
    final growthStage = cropData['growthStage'] ?? 'seedling';
    final irrigationNeeded = cropData['irrigationNeeded'] ?? false;
    final pestAlert = cropData['pestAlert'] ?? false;
    final notes = cropData['notes'] ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Crop Details: $name'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCropStatItem('Area', '${area.toStringAsFixed(1)} ha', Icons.landscape, const Color(0xFF2E7D32)),
              _buildCropStatItem('Yield', '${yield.toStringAsFixed(1)} t', Icons.trending_up, const Color(0xFFFF6B35)),
              _buildCropStatItem('Health', '$health%', Icons.favorite, _getHealthColor(health)),
              _buildCropStatItem('Growth Stage', growthStage.replaceAll('_', ' ').toUpperCase(), Icons.timeline, const Color(0xFF007BFF)),
              _buildCropStatItem('Days Planted', _getDaysPlanted(plantedDate).toString(), Icons.calendar_today, const Color(0xFF6F42C1)),
              if (irrigationNeeded)
                _buildCropStatItem('Irrigation Needed', 'Yes', Icons.water_drop, const Color(0xFF2196F3)),
              if (pestAlert)
                _buildCropStatItem('Pest Alert', 'Yes', Icons.warning, const Color(0xFFF44336)),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildCropStatItem('Notes', notes, Icons.note, Colors.blue),
              ],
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

  void _showUpdateStatusDialog(String cropId, Map<String, dynamic> cropData) {
    final status = cropData['status'] ?? 'active';
    final statusOptions = ['active', 'growing', 'flowering', 'fruiting', 'harvested', 'failed'];
    final selectedStatus = statusOptions.indexOf(status);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Crop Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: statusOptions.map((s) {
            return ListTile(
              title: Text(s.replaceAll('_', ' ').toUpperCase()),
              leading: Radio<String>(
                value: s,
                groupValue: status,
                onChanged: (value) {
                  setState(() {
                    cropData['status'] = value;
                    _firestore.collection('crops').doc(cropId).update(cropData);
                  });
                  Navigator.pop(context);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  void _showUpdateHealthDialog(String cropId, Map<String, dynamic> cropData) {
    final healthController = TextEditingController(text: cropData['health'].toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Crop Health'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: healthController,
              decoration: const InputDecoration(
                labelText: 'Health (%)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              maxLength: 3,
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
              final health = int.tryParse(healthController.text) ?? 100;
              setState(() {
                cropData['health'] = health;
                _firestore.collection('crops').doc(cropId).update(cropData);
              });
              Navigator.pop(context);
            },
            child: const Text('Update Health'),
          ),
        ],
      ),
    );
  }

  void _showIrrigationStatusDialog(String cropId, Map<String, dynamic> cropData) {
    final irrigationController = TextEditingController(text: cropData['irrigationNeeded'] ? 'Yes' : 'No');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Irrigation Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: irrigationController,
              decoration: const InputDecoration(
                labelText: 'Irrigation Needed (Yes/No)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.text,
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
              final irrigation = irrigationController.text.toLowerCase() == 'yes';
              setState(() {
                cropData['irrigationNeeded'] = irrigation;
                _firestore.collection('crops').doc(cropId).update(cropData);
              });
              Navigator.pop(context);
            },
            child: const Text('Update Irrigation Status'),
          ),
        ],
      ),
    );
  }

  void _showPestControlDialog(String cropId, Map<String, dynamic> cropData) {
    final pestController = TextEditingController(text: cropData['pestAlert'] ? 'Yes' : 'No');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Pest Control Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pestController,
              decoration: const InputDecoration(
                labelText: 'Pest Alert (Yes/No)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.text,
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
              final pest = pestController.text.toLowerCase() == 'yes';
              setState(() {
                cropData['pestAlert'] = pest;
                _firestore.collection('crops').doc(cropId).update(cropData);
              });
              Navigator.pop(context);
            },
            child: const Text('Update Pest Control Status'),
          ),
        ],
      ),
    );
  }

  void _showAddNotesDialog(String cropId, Map<String, dynamic> cropData) {
    final notesController = TextEditingController(text: cropData['notes'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Notes'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(
            labelText: 'Notes',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                cropData['notes'] = notesController.text;
                _firestore.collection('crops').doc(cropId).update(cropData);
              });
              Navigator.pop(context);
            },
            child: const Text('Save Notes'),
          ),
        ],
      ),
    );
  }

  void _showEditCropDialog(BuildContext context, String cropId, Map<String, dynamic> cropData) {
    // Implementation for editing crop
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon!')),
    );
  }

  void _deleteCrop(String cropId, String cropName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Crop'),
        content: Text('Are you sure you want to delete "$cropName"?'),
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
      await _firestore.collection('crops').doc(cropId).delete();
      
      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'crop',
        'title': 'Deleted crop: $cropName',
        'description': 'Removed crop from management system',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Crop "$cropName" deleted successfully!')),
        );
      }
    }
  }

  void _harvestCrop(String cropId, Map<String, dynamic> cropData) async {
    final yieldController = TextEditingController();
    
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Harvest Crop'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Mark "${cropData['name']}" as harvested'),
            const SizedBox(height: 16),
            TextField(
              controller: yieldController,
              decoration: const InputDecoration(
                labelText: 'Yield (tons)',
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
              final yield = double.tryParse(yieldController.text) ?? 0.0;
              Navigator.pop(context, {'yield': yield});
            },
            child: const Text('Harvest'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _firestore.collection('crops').doc(cropId).update({
        'status': 'harvested',
        'yield': result['yield'],
        'harvestedAt': Timestamp.now(),
      });

      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'crop',
        'title': 'Harvested crop: ${cropData['name']}',
        'description': 'Harvested ${result['yield']} tons',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Crop "${cropData['name']}" harvested successfully!')),
        );
      }
    }
  }
} 