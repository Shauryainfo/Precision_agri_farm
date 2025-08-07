import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SustainabilityPage extends StatefulWidget {
  const SustainabilityPage({super.key});

  @override
  State<SustainabilityPage> createState() => _SustainabilityPageState();
}

class _SustainabilityPageState extends State<SustainabilityPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Sustainability',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddPracticeDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildOverviewCards(),
          Expanded(
            child: _buildPracticesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCards() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('sustainability_practices').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()));
        }

        final practices = snapshot.data!.docs;
        final activePractices = practices.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'active').length;
        final totalImpact = practices.fold<double>(0, (sum, doc) {
          final data = doc.data() as Map<String, dynamic>;
          return sum + (data['impactScore'] ?? 0);
        });
        final averageScore = practices.isEmpty ? 0 : totalImpact / practices.length;

        return Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildOverviewCard('Active Practices', activePractices.toString(), Icons.nature, Colors.green),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard('Total Impact', totalImpact.toStringAsFixed(0), Icons.eco, Colors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildOverviewCard('Avg Score', averageScore.toStringAsFixed(1), Icons.trending_up, Colors.orange),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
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
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPracticesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('sustainability_practices').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final practices = snapshot.data!.docs;
        if (practices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.nature, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No sustainability practices',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the + button to add your first practice',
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
          itemCount: practices.length,
          itemBuilder: (context, index) {
            final practiceData = practices[index].data() as Map<String, dynamic>;
            return _buildPracticeCard(practices[index].id, practiceData);
          },
        );
      },
    );
  }

  Widget _buildPracticeCard(String practiceId, Map<String, dynamic> practiceData) {
    final name = practiceData['name'] ?? 'Unknown Practice';
    final category = practiceData['category'] ?? 'General';
    final status = practiceData['status'] ?? 'active';
    final description = practiceData['description'] ?? '';
    final impactScore = practiceData['impactScore'] ?? 0;
    final implementationDate = practiceData['implementationDate'] as Timestamp?;
    final cost = practiceData['cost'] ?? 0.0;
    final savings = practiceData['savings'] ?? 0.0;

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
                    color: _getCategoryColor(category).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getCategoryIcon(category),
                    color: _getCategoryColor(category),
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
                        'Category: $category',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) => _handlePracticeAction(value, practiceId, practiceData),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'update', child: Text('Update Impact')),
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ],
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildPracticeInfo('Impact Score', '$impactScore'),
                ),
                Expanded(
                  child: _buildPracticeInfo('Cost', '\$${cost.toStringAsFixed(0)}'),
                ),
                Expanded(
                  child: _buildPracticeInfo('Savings', '\$${savings.toStringAsFixed(0)}'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: impactScore / 100,
              backgroundColor: Colors.grey[200],
              valueColor: AlwaysStoppedAnimation<Color>(_getImpactColor(impactScore)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (implementationDate != null)
                  Expanded(
                    child: Text(
                      'Implemented: ${_formatDate(implementationDate)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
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
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPracticeInfo(String label, String value) {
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

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'water conservation':
        return Colors.blue;
      case 'soil health':
        return Colors.brown;
      case 'energy efficiency':
        return Colors.orange;
      case 'waste reduction':
        return Colors.green;
      case 'biodiversity':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'water conservation':
        return Icons.water_drop;
      case 'soil health':
        return Icons.eco;
      case 'energy efficiency':
        return Icons.flash_on;
      case 'waste reduction':
        return Icons.recycling;
      case 'biodiversity':
        return Icons.nature;
      default:
        return Icons.nature;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'planned':
        return Colors.blue;
      case 'completed':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _getImpactColor(int impactScore) {
    if (impactScore >= 80) return Colors.green;
    if (impactScore >= 60) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAddPracticeDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    String name = '';
    String category = 'Water Conservation';
    String description = '';
    double cost = 0.0;
    double expectedSavings = 0.0;
    DateTime? implementationDate;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Sustainability Practice'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Practice Name',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value?.isEmpty == true ? 'Required' : null,
                  onSaved: (value) => name = value ?? '',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  value: category,
                  items: ['Water Conservation', 'Soil Health', 'Energy Efficiency', 'Waste Reduction', 'Biodiversity'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) => category = value ?? 'Water Conservation',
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
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Cost (\$)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (value) => cost = double.tryParse(value ?? '0') ?? 0.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Expected Savings (\$)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        onSaved: (value) => expectedSavings = double.tryParse(value ?? '0') ?? 0.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Implementation Date'),
                  subtitle: Text(implementationDate?.toString().split(' ')[0] ?? 'Select date'),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => implementationDate = date);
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
                
                // Calculate impact score based on category and savings
                final impactScore = _calculateImpactScore(category, expectedSavings, cost);
                
                await _firestore.collection('sustainability_practices').add({
                  'name': name,
                  'category': category,
                  'description': description,
                  'cost': cost,
                  'savings': expectedSavings,
                  'impactScore': impactScore,
                  'status': 'active',
                  'implementationDate': implementationDate != null ? Timestamp.fromDate(implementationDate!) : Timestamp.now(),
                  'createdBy': _auth.currentUser?.uid,
                  'createdAt': Timestamp.now(),
                });

                // Add activity
                await _firestore.collection('agronomist_activities').add({
                  'type': 'sustainability',
                  'title': 'Added sustainability practice: $name',
                  'description': 'Category: $category, Impact Score: $impactScore',
                  'status': 'completed',
                  'timestamp': Timestamp.now(),
                  'userId': _auth.currentUser?.uid,
                });

                if (mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Sustainability practice "$name" added successfully!')),
                  );
                }
              }
            },
            child: const Text('Add Practice'),
          ),
        ],
      ),
    );
  }

  int _calculateImpactScore(String category, double savings, double cost) {
    // Simple impact score calculation
    double baseScore = 50;
    
    // Category bonus
    switch (category.toLowerCase()) {
      case 'water conservation':
        baseScore += 20;
        break;
      case 'soil health':
        baseScore += 25;
        break;
      case 'energy efficiency':
        baseScore += 15;
        break;
      case 'waste reduction':
        baseScore += 20;
        break;
      case 'biodiversity':
        baseScore += 30;
        break;
    }
    
    // Savings bonus (up to 20 points)
    if (savings > 0) {
      baseScore += (savings / 1000) * 20; // 20 points for every $1000 saved
    }
    
    // Cost efficiency bonus (up to 10 points)
    if (cost > 0 && savings > cost) {
      baseScore += 10;
    }
    
    return baseScore.clamp(0, 100).round();
  }

  void _handlePracticeAction(String action, String practiceId, Map<String, dynamic> practiceData) async {
    switch (action) {
      case 'update':
        _updateImpact(practiceId, practiceData);
        break;
      case 'edit':
        _showEditPracticeDialog(context, practiceId, practiceData);
        break;
      case 'delete':
        _deletePractice(practiceId, practiceData['name']);
        break;
    }
  }

  void _updateImpact(String practiceId, Map<String, dynamic> practiceData) async {
    final impactController = TextEditingController(text: (practiceData['impactScore'] ?? 0).toString());
    
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Impact Score'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Update impact score for "${practiceData['name']}"'),
            const SizedBox(height: 16),
            TextField(
              controller: impactController,
              decoration: const InputDecoration(
                labelText: 'Impact Score (0-100)',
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
              final impact = int.tryParse(impactController.text) ?? 0;
              if (impact >= 0 && impact <= 100) {
                Navigator.pop(context, impact);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _firestore.collection('sustainability_practices').doc(practiceId).update({
        'impactScore': result,
      });

      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'sustainability',
        'title': 'Updated impact score: ${practiceData['name']}',
        'description': 'New impact score: $result',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impact score updated to $result for "${practiceData['name']}"')),
        );
      }
    }
  }

  void _showEditPracticeDialog(BuildContext context, String practiceId, Map<String, dynamic> practiceData) {
    // Implementation for editing practice
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit functionality coming soon!')),
    );
  }

  void _deletePractice(String practiceId, String practiceName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Sustainability Practice'),
        content: Text('Are you sure you want to delete "$practiceName"?'),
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
      await _firestore.collection('sustainability_practices').doc(practiceId).delete();
      
      // Add activity
      await _firestore.collection('agronomist_activities').add({
        'type': 'sustainability',
        'title': 'Deleted sustainability practice: $practiceName',
        'description': 'Removed practice from records',
        'status': 'completed',
        'timestamp': Timestamp.now(),
        'userId': _auth.currentUser?.uid,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sustainability practice "$practiceName" deleted successfully!')),
        );
      }
    }
  }
} 