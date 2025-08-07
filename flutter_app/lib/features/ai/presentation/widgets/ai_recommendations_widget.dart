import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/plant_disease_service.dart';
import '../pages/disease_analysis_result_page.dart';
import '../../../../generated/app_localizations.dart';

class AIRecommendationsWidget extends StatefulWidget {
  final String title;
  final bool showDiseaseDetection;
  final bool showQuickActions;
  final Function(Map<String, dynamic>)? onAnalysisComplete;

  const AIRecommendationsWidget({
    super.key,
    this.title = '',
    this.showDiseaseDetection = true,
    this.showQuickActions = true,
    this.onAnalysisComplete,
  });

  @override
  State<AIRecommendationsWidget> createState() => _AIRecommendationsWidgetState();
}

class _AIRecommendationsWidgetState extends State<AIRecommendationsWidget> {
  bool _isAnalyzing = false;
  List<Map<String, dynamic>> _recommendations = [];
  List<Map<String, dynamic>> _diseaseAnalysis = [];
  final PlantDiseaseService _diseaseService = PlantDiseaseService();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
    _loadDiseaseAnalysis();
  }

  Future<void> _loadRecommendations() async {
    // Simulate API call for recommendations
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _recommendations = [
        {
          'type': 'Irrigation',
          'title': AppLocalizations.of(context)!.optimizeIrrigationSchedule,
          'description': AppLocalizations.of(context)!.basedOnWeatherForecastReduceIrrigation,
          'priority': 'high',
          'confidence': 0.85,
        },
        {
          'type': 'Fertilizer',
          'title': AppLocalizations.of(context)!.applyNitrogenFertilizer,
          'description': AppLocalizations.of(context)!.soilAnalysisShowsNitrogenDeficiency,
          'priority': 'medium',
          'confidence': 0.78,
        },
        {
          'type': 'Pest Control',
          'title': AppLocalizations.of(context)!.monitorForAphids,
          'description': AppLocalizations.of(context)!.weatherConditionsFavorAphidDevelopment,
          'priority': 'low',
          'confidence': 0.65,
        },
      ];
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
        SnackBar(content: Text(AppLocalizations.of(context)!.errorPickingImage(e.toString()))),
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
          content: Text(AppLocalizations.of(context)!.errorAnalyzingImage(e.toString())),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.selectImageSource),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(AppLocalizations.of(context)!.camera),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(AppLocalizations.of(context)!.gallery),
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
            child: Text(AppLocalizations.of(context)!.cancel),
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
                Icon(Icons.psychology, color: AppTheme.primaryColor),
                const SizedBox(width: 8),
                Text(
                  widget.title.isNotEmpty ? widget.title : AppLocalizations.of(context)!.aiInsights,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                if (widget.showQuickActions)
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadRecommendations,
                  ),
              ],
            ),
            const SizedBox(height: 16),

            // Disease Detection Section
            if (widget.showDiseaseDetection) ...[
              _buildDiseaseDetectionSection(),
              const SizedBox(height: 16),
            ],

            // AI Recommendations Section
            _buildRecommendationsSection(),
            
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
              Text(
                AppLocalizations.of(context)!.plantDiseaseDetection,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.analyzePlantHealthUsingAi,
            style: const TextStyle(fontSize: 14, color: Colors.grey),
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
                  label: Text(_isAnalyzing ? AppLocalizations.of(context)!.analyzing : AppLocalizations.of(context)!.analyzePlant),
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
                    label: Text(AppLocalizations.of(context)!.analyze),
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

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.aiRecommendations,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._recommendations.map((recommendation) => _buildRecommendationCard(recommendation)),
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
        Text(
          AppLocalizations.of(context)!.recentDiseaseAnalysis,
          style: const TextStyle(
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
    final diseaseName = analysis['disease_name'] ?? AppLocalizations.of(context)!.unknown;
    final confidence = analysis['confidence'] ?? 0.0;
    final severity = analysis['severity'] ?? AppLocalizations.of(context)!.unknown;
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
            Text('${AppLocalizations.of(context)!.severity}: $severity'),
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
      case 'irrigation':
        return Icons.water_drop;
      case 'fertilizer':
        return Icons.eco;
      case 'pest control':
        return Icons.bug_report;
      default:
        return Icons.lightbulb;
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
      return AppLocalizations.of(context)!.unknownTime;
    }
  }
} 