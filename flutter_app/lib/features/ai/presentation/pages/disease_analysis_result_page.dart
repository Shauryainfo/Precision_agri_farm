import 'package:flutter/material.dart';
import 'dart:io';
import '../../../../core/theme/app_theme.dart';

class DiseaseAnalysisResultPage extends StatelessWidget {
  final Map<String, dynamic> analysisResult;
  final File? imageFile;

  const DiseaseAnalysisResultPage({
    super.key,
    required this.analysisResult,
    this.imageFile,
  });

  @override
  Widget build(BuildContext context) {
    final diseaseName = analysisResult['disease_name'] ?? 'Unknown';
    final confidence = analysisResult['confidence'] ?? 0.0;
    final severity = analysisResult['severity'] ?? 'Unknown';
    final symptoms = analysisResult['symptoms'] ?? '';
    final treatment = analysisResult['treatment'] ?? '';
    final recommendations = analysisResult['recommendations'] ?? [];
    final analysisMethod = analysisResult['analysis_method'] ?? 'Unknown';
    final timestamp = analysisResult['timestamp'] ?? DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Disease Analysis Result'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareResult(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with disease info
            _buildDiseaseHeader(diseaseName, confidence, severity),
            const SizedBox(height: 20),

            // Image preview
            if (imageFile != null) ...[
              _buildImagePreview(),
              const SizedBox(height: 20),
            ],

            // Analysis details
            _buildAnalysisDetails(analysisMethod, timestamp),
            const SizedBox(height: 20),

            // Symptoms section
            _buildSymptomsSection(symptoms),
            const SizedBox(height: 20),

            // Treatment section
            _buildTreatmentSection(treatment),
            const SizedBox(height: 20),

            // Recommendations
            _buildRecommendationsSection(recommendations),
            const SizedBox(height: 20),

            // Action buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseHeader(String diseaseName, double confidence, String severity) {
    Color severityColor;
    IconData severityIcon;
    
    switch (severity.toLowerCase()) {
      case 'high':
        severityColor = Colors.red;
        severityIcon = Icons.warning;
        break;
      case 'medium':
        severityColor = Colors.orange;
        severityIcon = Icons.info;
        break;
      case 'low':
        severityColor = Colors.yellow;
        severityIcon = Icons.check_circle;
        break;
      default:
        severityColor = Colors.green;
        severityIcon = Icons.check_circle;
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Icon(severityIcon, color: severityColor, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        diseaseName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Severity: $severity',
                        style: TextStyle(
                          fontSize: 16,
                          color: severityColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: severityColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${(confidence * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: confidence,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(severityColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Card(
      elevation: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.photo, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Analyzed Image',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(4),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(4),
              ),
              child: Image.file(
                imageFile!,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisDetails(String analysisMethod, dynamic timestamp) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.analytics, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Analysis Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDetailRow('Method', analysisMethod.toUpperCase()),
            _buildDetailRow('Date', _formatTimestamp(timestamp)),
            _buildDetailRow('Time', _formatTime(timestamp)),
          ],
        ),
      ),
    );
  }

  Widget _buildSymptomsSection(String symptoms) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.visibility, color: Colors.orange),
                const SizedBox(width: 8),
                const Text(
                  'Symptoms',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              symptoms,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentSection(String treatment) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.healing, color: Colors.green),
                const SizedBox(width: 8),
                const Text(
                  'Treatment',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              treatment,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection(List<dynamic> recommendations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Treatment Recommendations',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...recommendations.map((recommendation) => _buildRecommendationCard(recommendation)),
      ],
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> recommendation) {
    final type = recommendation['type'] ?? '';
    final title = recommendation['title'] ?? '';
    final message = recommendation['message'] ?? '';
    final priority = recommendation['priority'] ?? 'medium';
    final action = recommendation['action'] ?? '';
    final icon = recommendation['icon'] ?? '📋';
    final details = recommendation['details'] ?? [];
    final recoveryTime = recommendation['recovery_time'];

    Color priorityColor;
    switch (priority) {
      case 'urgent':
        priorityColor = Colors.red;
        break;
      case 'high':
        priorityColor = Colors.orange;
        break;
      case 'medium':
        priorityColor = Colors.blue;
        break;
      case 'low':
        priorityColor = Colors.green;
        break;
      default:
        priorityColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: ExpansionTile(
        leading: Text(icon, style: const TextStyle(fontSize: 24)),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(message),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: priorityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                priority.toUpperCase(),
                style: TextStyle(
                  color: priorityColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () => _handleAction(action, type, details),
          style: ElevatedButton.styleFrom(
            backgroundColor: priorityColor,
            foregroundColor: Colors.white,
          ),
          child: Text(action),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (type == 'fertilizer') ...[
                  const Text(
                    'Recommended Products:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...details.map((fertilizer) => _buildFertilizerCard(fertilizer)),
                ] else if (details.isNotEmpty) ...[
                  const Text(
                    'Detailed Steps:',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...details.map((detail) => _buildDetailItem(detail)),
                ],
                if (recoveryTime != null && recoveryTime != 'N/A') ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.schedule, color: Colors.blue),
                        const SizedBox(width: 8),
                        Text(
                          'Expected Recovery Time: $recoveryTime',
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFertilizerCard(Map<String, dynamic> fertilizer) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              fertilizer['name'] ?? '',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fertilizer['description'] ?? '',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            _buildDetailRow('Application', fertilizer['application_rate'] ?? ''),
            _buildDetailRow('Price', fertilizer['price_range'] ?? ''),
            if (fertilizer['brands'] != null) ...[
              const SizedBox(height: 4),
              Text(
                'Brands: ${(fertilizer['brands'] as List).join(', ')}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              detail,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _scheduleReminder(context),
            icon: const Icon(Icons.schedule),
            label: const Text('Set Reminder'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _saveToNotes(context),
            icon: const Icon(Icons.save),
            label: const Text('Save Notes'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  void _handleAction(String action, String type, List<dynamic> details) {
    // Handle different actions based on type
    switch (type) {
      case 'treatment':
        _showTreatmentGuide(details);
        break;
      case 'fertilizer':
        _showFertilizerGuide(details);
        break;
      case 'prevention':
        _showPreventionGuide(details);
        break;
      case 'monitoring':
        _showMonitoringGuide(details);
        break;
      default:
        _showGenericAction(action);
    }
  }

  void _showTreatmentGuide(List<dynamic> details) {
    // Show detailed treatment guide
    print('Showing treatment guide: $details');
  }

  void _showFertilizerGuide(List<dynamic> details) {
    // Show fertilizer application guide
    print('Showing fertilizer guide: $details');
  }

  void _showPreventionGuide(List<dynamic> details) {
    // Show prevention strategies
    print('Showing prevention guide: $details');
  }

  void _showMonitoringGuide(List<dynamic> details) {
    // Show monitoring checklist
    print('Showing monitoring guide: $details');
  }

  void _showGenericAction(String action) {
    // Show generic action dialog
    print('Showing action: $action');
  }

  void _scheduleReminder(BuildContext context) {
    // Schedule treatment reminder
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reminder scheduled for treatment application'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _saveToNotes(BuildContext context) {
    // Save analysis to notes
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Analysis saved to notes'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _shareResult(BuildContext context) {
    // Share analysis result
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sharing analysis result...'),
        backgroundColor: Colors.orange,
      ),
    );
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is String) {
      return DateTime.parse(timestamp).toString().substring(0, 10);
    } else if (timestamp is DateTime) {
      return timestamp.toString().substring(0, 10);
    }
    return 'Unknown';
  }

  String _formatTime(dynamic timestamp) {
    if (timestamp is String) {
      return DateTime.parse(timestamp).toString().substring(11, 16);
    } else if (timestamp is DateTime) {
      return timestamp.toString().substring(11, 16);
    }
    return 'Unknown';
  }
} 