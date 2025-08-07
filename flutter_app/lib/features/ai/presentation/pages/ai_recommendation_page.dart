import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/plant_disease_service.dart';
import '../pages/disease_analysis_result_page.dart';

class AIRecommendationPage extends StatefulWidget {
  const AIRecommendationPage({super.key});

  @override
  State<AIRecommendationPage> createState() => _AIRecommendationPageState();
}

class _AIRecommendationPageState extends State<AIRecommendationPage> {
  bool _isAnalyzing = false;
  List<Map<String, dynamic>> _diseaseAnalysis = [];
  final PlantDiseaseService _diseaseService = PlantDiseaseService();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadDiseaseAnalysis();
  }

  Future<void> _loadDiseaseAnalysis() async {
    final analysis = await _diseaseService.getRecentAnalysis();
    setState(() {
      _diseaseAnalysis = analysis;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);
      
      if (pickedFile != null) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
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
      
      // Reload analysis history
      await _loadDiseaseAnalysis();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analysis failed: $e')),
      );
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Recommendations'),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Disease Detection Section
            _buildDiseaseDetectionSection(),
            const SizedBox(height: 24),
            
            // AI Recommendations Section
            _buildRecommendationsSection(),
            const SizedBox(height: 24),
            
            // Recent Analysis Section
            if (_diseaseAnalysis.isNotEmpty) _buildRecentAnalysisSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseDetectionSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.camera_alt, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Plant Disease Detection',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Image Preview
            if (_selectedImage != null) ...[
              Container(
                width: double.infinity,
                height: 200,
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
              const SizedBox(height: 16),
            ],
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showImageSourceDialog,
                    icon: const Icon(Icons.add_a_photo),
                    label: Text(_selectedImage == null ? 'Select Image' : 'Change Image'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                if (_selectedImage != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isAnalyzing ? null : _analyzePlantDisease,
                      icon: _isAnalyzing 
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.psychology),
                      label: Text(_isAnalyzing ? 'Analyzing...' : 'Analyze'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[600],
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'AI Recommendations',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Sample recommendations
            _buildRecommendationCard(
              'Crop Health Monitoring',
              'Regular monitoring of crop health can prevent disease outbreaks',
              Icons.monitor_heart,
              Colors.green,
            ),
            const SizedBox(height: 8),
            _buildRecommendationCard(
              'Optimal Irrigation',
              'Adjust irrigation based on soil moisture and weather conditions',
              Icons.water_drop,
              Colors.blue,
            ),
            const SizedBox(height: 8),
            _buildRecommendationCard(
              'Fertilizer Management',
              'Use soil testing results to optimize fertilizer application',
              Icons.eco,
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(String title, String description, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAnalysisSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Recent Analysis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            ..._diseaseAnalysis.take(3).map((analysis) => _buildDiseaseAnalysisCard(analysis)),
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseAnalysisCard(Map<String, dynamic> analysis) {
    final diseaseName = analysis['disease_name'] ?? 'Unknown';
    final confidence = analysis['confidence'] ?? 0.0;
    final timestamp = analysis['timestamp'] ?? DateTime.now();
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _getDiseaseColor(diseaseName),
            child: Icon(
              _getDiseaseIcon(diseaseName),
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  diseaseName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  'Confidence: ${(confidence * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  '${timestamp.toString().substring(0, 16)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getDiseaseColor(String diseaseName) {
    if (diseaseName.toLowerCase().contains('healthy')) {
      return Colors.green;
    } else if (diseaseName.toLowerCase().contains('blight')) {
      return Colors.red;
    } else if (diseaseName.toLowerCase().contains('mildew')) {
      return Colors.orange;
    } else {
      return Colors.grey;
    }
  }

  IconData _getDiseaseIcon(String diseaseName) {
    if (diseaseName.toLowerCase().contains('healthy')) {
      return Icons.check_circle;
    } else if (diseaseName.toLowerCase().contains('blight')) {
      return Icons.warning;
    } else if (diseaseName.toLowerCase().contains('mildew')) {
      return Icons.cloud;
    } else {
      return Icons.help;
    }
  }
} 