import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/real_time_field_service.dart';
import '../widgets/add_field_form.dart';
import 'package:intl/intl.dart';
import '../../../../generated/app_localizations.dart';

class FieldsPage extends StatefulWidget {
  const FieldsPage({super.key});

  @override
  State<FieldsPage> createState() => _FieldsPageState();
}

class _FieldsPageState extends State<FieldsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final RealTimeFieldService _fieldService = RealTimeFieldService();
  
  String _selectedStatus = 'All';
  String _selectedCrop = 'All';
  bool _isLoading = false;
  List<Map<String, dynamic>> _fields = [];
  
  @override
  void initState() {
    super.initState();
    _initializeRealTimeData();
  }
  
  void _initializeRealTimeData() {
    _fieldService.initialize();
    _fieldService.loadFieldsFromFirestore();
  }
  
  @override
  void dispose() {
    _fieldService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.fieldManagement),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location),
            onPressed: _addNewField,
          ),
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: _viewFieldMap,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<List<Map<String, dynamic>>>(
              stream: _fieldService.getAllFieldsStream(),
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  _fields = snapshot.data!;
                }
                
                return Column(
                  children: [
                    _buildFilterSection(isDarkMode),
                    Expanded(
                      child: _fields.isEmpty
                          ? _buildEmptyState(isDarkMode)
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _fields.length,
                              itemBuilder: (context, index) {
                                final field = _fields[index];
                                return _buildFieldCard(field, isDarkMode);
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildFilterSection(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
        child: Row(
          children: [
            Expanded(
            child: DropdownButtonFormField<String>(
                value: _selectedStatus,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.status,
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
                items: [
                DropdownMenuItem(value: 'All', child: Text(AppLocalizations.of(context)!.all)),
                DropdownMenuItem(value: 'Active', child: Text(AppLocalizations.of(context)!.active)),
                DropdownMenuItem(value: 'Inactive', child: Text(AppLocalizations.of(context)!.inactive)),
              ],
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
            child: DropdownButtonFormField<String>(
                value: _selectedCrop,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.cropType,
                border: const OutlineInputBorder(),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
                items: [
                DropdownMenuItem(value: 'All', child: Text(AppLocalizations.of(context)!.all)),
                DropdownMenuItem(value: 'Wheat', child: Text(AppLocalizations.of(context)!.wheat)),
                DropdownMenuItem(value: 'Rice', child: Text(AppLocalizations.of(context)!.rice)),
                DropdownMenuItem(value: 'Corn', child: Text(AppLocalizations.of(context)!.corn)),
                DropdownMenuItem(value: 'Cotton', child: Text(AppLocalizations.of(context)!.cotton)),
              ],
                onChanged: (value) {
                  setState(() {
                    _selectedCrop = value!;
                  });
                },
              ),
            ),
          ],
        ),
    );
  }

  Widget _buildFieldCard(Map<String, dynamic> field, bool isDarkMode) {
    final fieldName = field['name'] ?? 'Unknown Field';
    final location = field['location'] ?? 'Unknown Location';
    final area = field['area']?.toString() ?? '0';
    final cropType = field['cropType'] ?? 'Unknown';
    final moisture = field['moisture']?.toString() ?? '0';
    final status = field['status'] ?? 'Unknown';
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status),
          child: Icon(
            Icons.agriculture,
            color: Colors.white,
            size: 24,
          ),
        ),
        title: Text(
          fieldName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              location,
              style: TextStyle(
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                _buildInfoChip('$area ${AppLocalizations.of(context)!.ha}', Icons.area_chart),
                _buildInfoChip('$cropType ${AppLocalizations.of(context)!.crop}', Icons.spa),
                _buildInfoChip('$moisture% ${AppLocalizations.of(context)!.moisture}', Icons.water_drop),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _getStatusColor(status)),
                ),
                child: Text(
                  _getLocalizedStatus(status),
                  style: TextStyle(
                    color: _getStatusColor(status),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              onSelected: (value) => _handleFieldAction(value, field),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit, size: 20),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.edit),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'irrigation',
                  child: Row(
                    children: [
                      const Icon(Icons.water_drop, size: 20),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.irrigation),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'fertilizer',
                  child: Row(
                    children: [
                      const Icon(Icons.eco, size: 20),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.fertilizer),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'harvest',
                  child: Row(
                    children: [
                      const Icon(Icons.agriculture, size: 20),
                      const SizedBox(width: 8),
                      Text(AppLocalizations.of(context)!.harvest),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.grey[600]),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[700],
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isDarkMode) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.agriculture,
            size: 64,
            color: isDarkMode ? Colors.white54 : Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.noFieldsFound,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.addYourFirstField,
            style: TextStyle(
              fontSize: 16,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addNewField,
            icon: const Icon(Icons.add),
            label: Text(AppLocalizations.of(context)!.addField),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      case 'needs irrigation':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  String _getLocalizedStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppLocalizations.of(context)!.active;
      case 'needs irrigation':
        return AppLocalizations.of(context)!.needsIrrigation;
      default:
        return status;
    }
  }

  void _handleFieldAction(String action, Map<String, dynamic> field) {
    switch (action) {
      case 'edit':
        _editField(field);
        break;
      case 'irrigation':
        _manageIrrigation(field);
        break;
      case 'fertilizer':
        _manageFertilizer(field);
        break;
      case 'harvest':
        _manageHarvest(field);
        break;
    }
  }

  void _addNewField() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddFieldForm(),
      ),
    );
  }

  void _viewFieldMap() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.fieldMap),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.interactiveGpsMapping),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.features),
            Text(AppLocalizations.of(context)!.realTimeGpsTracking),
            Text(AppLocalizations.of(context)!.fieldBoundaryVisualization),
            Text(AppLocalizations.of(context)!.areaCalculation),
            Text(AppLocalizations.of(context)!.satelliteImageryOverlay),
            Text(AppLocalizations.of(context)!.fieldHistoryTracking),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  void _editField(Map<String, dynamic> field) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppLocalizations.of(context)!.editing} ${field['name']}...')),
    );
  }

  void _manageIrrigation(Map<String, dynamic> field) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppLocalizations.of(context)!.managingIrrigationFor} ${field['name']}...')),
    );
  }

  void _manageFertilizer(Map<String, dynamic> field) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppLocalizations.of(context)!.managingFertilizerFor} ${field['name']}...')),
    );
  }

  void _manageHarvest(Map<String, dynamic> field) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${AppLocalizations.of(context)!.managingHarvestFor} ${field['name']}...')),
    );
  }
} 
 