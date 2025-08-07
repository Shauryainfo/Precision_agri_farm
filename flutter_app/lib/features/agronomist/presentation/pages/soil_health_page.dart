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
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Soil Health',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildOverviewCards(),
          Expanded(
            child: _buildSoilTestsList(),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddSoilTestDialog(context),
          backgroundColor: Colors.brown[600],
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add, color: Colors.white, size: 24),
          label: const Text(
            'Add Soil Test',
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
      stream: _firestore.collection('soil_tests').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final tests = snapshot.data!.docs;
        final recentTests = tests.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final testDate = data['testDate'] as Timestamp?;
          if (testDate == null) return false;
          final daysSince = DateTime.now().difference(testDate.toDate()).inDays;
          return daysSince <= 30;
        }).length;

        final averagePh = tests.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['ph'] ?? 0);
        }) / (tests.isEmpty ? 1 : tests.length);

        final averageNitrogen = tests.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['nitrogen'] ?? 0);
        }) / (tests.isEmpty ? 1 : tests.length);

        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildOverviewCard('Recent Tests', recentTests.toString(), Icons.science, Colors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOverviewCard('Avg pH', averagePh.toStringAsFixed(1), Icons.water_drop, Colors.orange),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildOverviewCard('Avg Nitrogen', '${averageNitrogen.toStringAsFixed(1)}%', Icons.grass, Colors.green),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildSoilHealthIndicator(averagePh, averageNitrogen),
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

  Widget _buildSoilHealthIndicator(double ph, double nitrogen) {
    final healthScore = _calculateHealthScore(ph, nitrogen);
    final healthColor = _getHealthColor(healthScore);
    final healthStatus = _getHealthStatus(healthScore);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [healthColor.withOpacity(0.1), healthColor.withOpacity(0.05)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.eco, color: healthColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Overall Soil Health',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: healthColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        healthStatus,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: healthColor,
                        ),
                      ),
                      Text(
                        'Score: ${healthScore.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: healthScore / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(healthColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _calculateHealthScore(double ph, double nitrogen) {
    // Simple health score calculation based on pH and nitrogen levels
    double phScore = 0;
    if (ph >= 6.0 && ph <= 7.5) {
      phScore = 100; // Optimal range
    } else if (ph >= 5.5 && ph <= 8.0) {
      phScore = 70; // Acceptable range
    } else {
      phScore = 30; // Poor range
    }

    double nitrogenScore = 0;
    if (nitrogen >= 2.0 && nitrogen <= 5.0) {
      nitrogenScore = 100; // Optimal range
    } else if (nitrogen >= 1.0 && nitrogen <= 6.0) {
      nitrogenScore = 70; // Acceptable range
    } else {
      nitrogenScore = 30; // Poor range
    }

    return (phScore + nitrogenScore) / 2;
  }

  Color _getHealthColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getHealthStatus(double score) {
    if (score >= 80) return 'Excellent';
    if (score >= 60) return 'Good';
    if (score >= 40) return 'Fair';
    return 'Poor';
  }

  Widget _buildSoilTestsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('soil_tests').orderBy('testDate', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tests = snapshot.data!.docs;
        if (tests.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.eco, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No soil tests recorded',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first soil test',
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
          itemCount: tests.length,
          itemBuilder: (context, index) {
            final testData = tests[index].data() as Map<String, dynamic>;
            return _buildSoilTestCard(tests[index].id, testData);
          },
        );
      },
    );
  }

  Widget _buildSoilTestCard(String testId, Map<String, dynamic> testData) {
    final fieldName = testData['fieldName'] ?? 'Unknown Field';
    final testDate = testData['testDate'] as Timestamp?;
    final ph = testData['ph'] ?? 0.0;
    final nitrogen = testData['nitrogen'] ?? 0.0;
    final phosphorus = testData['phosphorus'] ?? 0.0;
    final potassium = testData['potassium'] ?? 0.0;
    final organicMatter = testData['organicMatter'] ?? 0.0;
    final notes = testData['notes'] ?? '';

    final healthScore = _calculateHealthScore(ph, nitrogen);
    final healthColor = _getHealthColor(healthScore);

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
                    color: healthColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.eco, color: healthColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fieldName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (testDate != null)
                        Text(
                          'Tested: ${_formatDate(testDate)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleTestAction(value, testId, testData),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildNutrientInfo('pH', ph.toStringAsFixed(1), _getPhColor(ph))),
                Expanded(child: _buildNutrientInfo('N', '${nitrogen.toStringAsFixed(1)}%', _getNutrientColor(nitrogen, 2.0, 5.0))),
                Expanded(child: _buildNutrientInfo('P', '${phosphorus.toStringAsFixed(1)}%', _getNutrientColor(phosphorus, 0.5, 2.0))),
                Expanded(child: _buildNutrientInfo('K', '${potassium.toStringAsFixed(1)}%', _getNutrientColor(potassium, 1.0, 3.0))),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildNutrientInfo('OM', '${organicMatter.toStringAsFixed(1)}%', _getNutrientColor(organicMatter, 2.0, 5.0)),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'Health Score',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        '${healthScore.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: healthColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  notes,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildNutrientInfo(String label, String value, Color color) {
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
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Color _getPhColor(double ph) {
    if (ph >= 6.0 && ph <= 7.5) return Colors.green;
    if (ph >= 5.5 && ph <= 8.0) return Colors.orange;
    return Colors.red;
  }

  Color _getNutrientColor(double value, double min, double max) {
    if (value >= min && value <= max) return Colors.green;
    if (value >= min * 0.5 && value <= max * 1.5) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddSoilTestDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String fieldName = '';
    double ph = 7.0;
    double nitrogen = 3.0;
    double phosphorus = 1.0;
    double potassium = 2.0;
    double organicMatter = 3.0;
    String notes = '';
    DateTime? testDate;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Soil Test'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Field Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => fieldName = value ?? '',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'pH',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        initialValue: ph.toString(),
                        validator: (value) {
                          if (value?.isEmpty == true) return 'Required';
                          final val = double.tryParse(value!);
                          if (val == null || val < 0 || val > 14) return '0-14';
                          return null;
                        },
                        onSaved: (value) => ph = double.tryParse(value ?? '7.0') ?? 7.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Nitrogen (%)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        initialValue: nitrogen.toString(),
                        validator: (value) {
                          if (value?.isEmpty == true) return 'Required';
                          final val = double.tryParse(value!);
                          if (val == null || val < 0) return 'Invalid';
                          return null;
                        },
                        onSaved: (value) => nitrogen = double.tryParse(value ?? '3.0') ?? 3.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Phosphorus (%)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        initialValue: phosphorus.toString(),
                        onSaved: (value) => phosphorus = double.tryParse(value ?? '1.0') ?? 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Potassium (%)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        initialValue: potassium.toString(),
                        onSaved: (value) => potassium = double.tryParse(value ?? '2.0') ?? 2.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Organic Matter (%)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  initialValue: organicMatter.toString(),
                  onSaved: (value) => organicMatter = double.tryParse(value ?? '3.0') ?? 3.0,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  onSaved: (value) => notes = value ?? '',
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Test Date'),
                  subtitle: Text(testDate?.toString().split(' ')[0] ?? 'Select date'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                    );
                    if (date != null) {
                      setState(() => testDate = date);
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
                
                await _firestore.collection('soil_tests').add({
                  'fieldName': fieldName,
                  'ph': ph,
                  'nitrogen': nitrogen,
                  'phosphorus': phosphorus,
                  'potassium': potassium,
                  'organicMatter': organicMatter,
                  'notes': notes,
                  'testDate': testDate != null ? Timestamp.fromDate(testDate!) : Timestamp.now(),
                  'createdBy': _auth.currentUser?.uid,
                  'createdAt': Timestamp.now(),
                });

                // Add activity
                await _firestore.collection('agronomist_activities').add({
                  'type': 'soil',
                  'title': 'Added soil test: $fieldName',
                  'description': 'pH: ${ph.toStringAsFixed(1)}, N: ${nitrogen.toStringAsFixed(1)}%',
                  'status': 'completed',
                  'timestamp': Timestamp.now(),
                  'userId': _auth.currentUser?.uid,
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Soil test for "$fieldName" added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add Test'),
          ),
        ],
      ),
    );
  }

  void _handleTestAction(String action, String testId, Map<String, dynamic> testData) async {
    switch (action) {
      case 'edit':
        _showEditTestDialog(context, testId, testData);
        break;
      case 'delete':
        _deleteTest(testId, testData['fieldName']);
        break;
    }
  }

  void _showEditTestDialog(BuildContext context, String testId, Map<String, dynamic> testData) {
    // Implementation for editing soil test
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon!')),
    );
  }

  void _deleteTest(String testId, String fieldName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Soil Test'),
        content: Text('Are you sure you want to delete the soil test for "$fieldName"?'),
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
      await _firestore.collection('soil_tests').doc(testId).delete();
      
      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'soil',
        'title': 'Deleted soil test: $fieldName',
        'description': 'Removed soil test from records',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Soil test for "$fieldName" deleted successfully!')),
        );
      }
    }
  }
} 