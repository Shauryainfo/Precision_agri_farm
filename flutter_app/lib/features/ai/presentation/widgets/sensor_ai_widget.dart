import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/plant_disease_service.dart';
import '../../../../core/models/sensor.dart';
import '../pages/disease_analysis_result_page.dart';

class SensorAIWidget extends StatefulWidget {
  final String title;
  final List<Sensor>? sensors;
  final Map<String, dynamic>? sensorData;
  final Function(Map<String, dynamic>)? onAnalysisComplete;

  const SensorAIWidget({
    super.key,
    this.title = 'Sensor AI Insights',
    this.sensors,
    this.sensorData,
    this.onAnalysisComplete,
  });

  @override
  State<SensorAIWidget> createState() => _SensorAIWidgetState();
}

class _SensorAIWidgetState extends State<SensorAIWidget> {
  bool _isAnalyzing = false;
  List<Map<String, dynamic>> _sensorRecommendations = [];
  List<Map<String, dynamic>> _diseaseAnalysis = [];
  final PlantDiseaseService _diseaseService = PlantDiseaseService();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadSensorRecommendations();
    _loadDiseaseAnalysis();
  }

  Future<void> _loadSensorRecommendations() async {
    // Generate sensor-specific recommendations based on sensor data
    await Future.delayed(const Duration(seconds: 1));

    final recommendations = <Map<String, dynamic>>[];

    // Add sensor-specific recommendations
    if (widget.sensors != null) {
      for (final sensor in widget.sensors!) {
        switch (sensor.type.toLowerCase()) {
          case 'temperature':
            recommendations.add({
              'type': 'Temperature',
              'title': 'Temperature Alert',
              'description': 'Monitor temperature fluctuations for optimal crop growth',
              'priority': 'medium',
              'confidence': 0.85,
              'sensor_id': sensor.id,
            });
            break;
          case 'humidity':
            recommendations.add({
              'type': 'Humidity',
              'title': 'Humidity Control',
              'description': 'Maintain optimal humidity levels to prevent disease',
              'priority': 'high',
              'confidence': 0.90,
              'sensor_id': sensor.id,
            });
            break;
          case 'soil_moisture':
            recommendations.add({
              'type': 'Irrigation',
              'title': 'Irrigation Schedule',
              'description': 'Adjust irrigation based on soil moisture readings',
              'priority': 'high',
              'confidence': 0.88,
              'sensor_id': sensor.id,
            });
            break;
          case 'ph':
            recommendations.add({
              'type': 'Soil Health',
              'title': 'pH Balance',
              'description': 'Monitor soil pH for optimal nutrient absorption',
              'priority': 'medium',
              'confidence': 0.75,
              'sensor_id': sensor.id,
            });
            break;
        }
      }
    }

    // Add general sensor recommendations
    recommendations.addAll([
      {
        'type': 'System',
        'title': 'Sensor Calibration',
        'description': 'Regular calibration ensures accurate readings',
        'priority': 'low',
        'confidence': 0.70,
      },
      {
        'type': 'Maintenance',
        'title': 'Battery Check',
        'description': 'Check sensor battery levels for continuous monitoring',
        'priority': 'medium',
        'confidence': 0.80,
      },
    ]);

    setState(() {
      _sensorRecommendations = recommendations;
    });
  }

  Future<void> _loadDiseaseAnalysis() async {
    final recentAnalysis = await _diseaseService.getRecentAnalysis();
    setState(() {
      _diseaseAnalysis = recentAnalysis;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await ImagePicker().pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
        await _analyzePlantDisease();
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _analyzePlantDisease() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final result = await _diseaseService.analyzePlantDisease(_selectedImage!);
      
      setState(() {
        _diseaseAnalysis.insert(0, result);
        _isAnalyzing = false;
      });

      // Call callback if provided
      if (widget.onAnalysisComplete != null) {
        widget.onAnalysisComplete!(result);
      }

      // Navigate to detailed result page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DiseaseAnalysisResultPage(
            analysisResult: result,
            imageFile: _selectedImage,
          ),
        ),
      );
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error analyzing image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.sensors, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadSensorRecommendations,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Sensor Data Integration Section
            if (widget.sensorData != null) ...[
              _buildSensorDataSection(),
              const SizedBox(height: 16),
            ],

            // Disease Detection Section
            _buildDiseaseDetectionSection(),
            const SizedBox(height: 16),

            // Sensor-Specific Recommendations
            _buildSensorRecommendationsSection(),
            
            // Recent Analysis Section
            if (_diseaseAnalysis.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildRecentAnalysisSection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSensorDataSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.sensors, color: Colors.blue[700]),
              const SizedBox(width: 8),
              const Text(
                'Sensor Data Analysis',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...widget.sensorData!.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              '${entry.key}: ${entry.value}',
              style: const TextStyle(fontSize: 14),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildDiseaseDetectionSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.camera_alt, color: Colors.green[700]),
              const SizedBox(width: 8),
              const Text(
                'Plant Disease Detection',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Analyze plant health using AI-powered image recognition',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isAnalyzing ? null : _showImageSourceDialog,
                  icon: _isAnalyzing 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.camera_alt),
                  label: Text(_isAnalyzing ? 'Analyzing...' : 'Analyze Plant'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              if (_selectedImage != null) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _analyzePlantDisease,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Analyze'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (_selectedImage != null) ...[
            const SizedBox(height: 12),
            Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  _selectedImage!,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSensorRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sensor-Based Recommendations',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._sensorRecommendations.map((recommendation) => _buildRecommendationCard(recommendation)),
      ],
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> recommendation) {
    Color priorityColor;
    switch (recommendation['priority']) {
      case 'high':
        priorityColor = Colors.red;
        break;
      case 'medium':
        priorityColor = Colors.orange;
        break;
      default:
        priorityColor = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: priorityColor.withOpacity(0.2),
          child: Icon(
            _getRecommendationIcon(recommendation['type']),
            color: priorityColor,
          ),
        ),
        title: Text(
          recommendation['title'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(recommendation['description']),
        trailing: Chip(
          label: Text('${(recommendation['confidence'] * 100).toInt()}%'),
          backgroundColor: priorityColor.withOpacity(0.2),
          labelStyle: TextStyle(color: priorityColor),
        ),
      ),
    );
  }

  Widget _buildRecentAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Disease Analysis',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._diseaseAnalysis.take(3).map((analysis) => _buildDiseaseAnalysisCard(analysis)),
      ],
    );
  }

  Widget _buildDiseaseAnalysisCard(Map<String, dynamic> analysis) {
    final diseaseName = analysis['disease_name'] ?? 'Unknown';
    final confidence = analysis['confidence'] ?? 0.0;
    final severity = analysis['severity'] ?? 'Unknown';
    final timestamp = analysis['timestamp'] ?? '';

    Color severityColor;
    switch (severity) {
      case 'High':
        severityColor = Colors.red;
        break;
      case 'Medium':
        severityColor = Colors.orange;
        break;
      default:
        severityColor = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: severityColor.withOpacity(0.2),
          child: Icon(
            _getDiseaseIcon(diseaseName),
            color: severityColor,
          ),
        ),
        title: Text(
          diseaseName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Severity: $severity'),
            if (timestamp.isNotEmpty)
              Text(
                _formatTimestamp(timestamp),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
          ],
        ),
        trailing: Chip(
          label: Text('${(confidence * 100).toInt()}%'),
          backgroundColor: severityColor.withOpacity(0.2),
          labelStyle: TextStyle(color: severityColor),
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DiseaseAnalysisResultPage(
                analysisResult: analysis,
                imageFile: null,
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getRecommendationIcon(String type) {
    switch (type.toLowerCase()) {
      case 'temperature':
        return Icons.thermostat;
      case 'humidity':
        return Icons.water_drop;
      case 'irrigation':
        return Icons.water;
      case 'soil health':
        return Icons.eco;
      case 'system':
        return Icons.settings;
      case 'maintenance':
        return Icons.build;
      default:
        return Icons.sensors;
    }
  }

  IconData _getDiseaseIcon(String diseaseName) {
    if (diseaseName.toLowerCase().contains('healthy')) {
      return Icons.check_circle;
    } else if (diseaseName.toLowerCase().contains('mildew')) {
      return Icons.cloud;
    } else if (diseaseName.toLowerCase().contains('rust')) {
      return Icons.warning;
    } else {
      return Icons.local_florist;
    }
  }

  String _formatTimestamp(String timestamp) {
    try {
      final dateTime = DateTime.parse(timestamp);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute}';
    } catch (e) {
      return 'Unknown time';
    }
  }
} 