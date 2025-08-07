import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/image_analysis_service.dart';
import '../../../../core/services/plant_disease_service.dart';
import '../../../../generated/app_localizations.dart';
import 'disease_analysis_result_page.dart';

class AIRecommendationsPage extends StatefulWidget {
  const AIRecommendationsPage({super.key});

  @override
  State<AIRecommendationsPage> createState() => _AIRecommendationsPageState();
}

class _AIRecommendationsPageState extends State<AIRecommendationsPage> {
  bool _isLoading = false;
  bool _isAnalyzing = false;
  List<Map<String, dynamic>> _recommendations = [];
  List<Map<String, dynamic>> _diseaseAnalysis = [];
  final ImageAnalysisService _imageService = ImageAnalysisService();
  final PlantDiseaseService _diseaseService = PlantDiseaseService();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadRecommendations();
    _loadDiseaseAnalysis();
  }

  Future<void> _loadRecommendations() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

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
      _isLoading = false;
    });
  }

  Future<void> _loadDiseaseAnalysis() async {
    // Load recent disease analysis results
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
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.aiInsights),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRecommendations,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Plant Disease Detection Section
                  _buildDiseaseDetectionSection(),
                  const SizedBox(height: 24),
                  
                  // AI Recommendations Section
                  _buildRecommendationsSection(),
                  const SizedBox(height: 24),
                  
                  // Recent Disease Analysis Section
                  if (_diseaseAnalysis.isNotEmpty) ...[
                    _buildRecentAnalysisSection(),
                    const SizedBox(height: 24),
                  ],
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
                Icon(Icons.psychology, color: AppTheme.primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  AppLocalizations.of(context)!.plantDiseaseDetection,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              AppLocalizations.of(context)!.analyzePlantHealthUsingAi,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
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
              const SizedBox(height: 12),
            ],
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isAnalyzing ? null : _showImageSourceDialog,
                    icon: const Icon(Icons.camera_alt),
                    label: Text(_selectedImage == null ? AppLocalizations.of(context)!.takePhoto : AppLocalizations.of(context)!.changePhoto),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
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
                          : const Icon(Icons.search),
                      label: Text(_isAnalyzing ? AppLocalizations.of(context)!.analyzing : AppLocalizations.of(context)!.analyze),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            
            // Analysis Progress
            if (_isAnalyzing) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              const Text(
                'Analyzing plant image for diseases...',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.lightbulb, color: AppTheme.primaryColor, size: 24),
            const SizedBox(width: 8),
            const Text(
              '🧠 AI Recommendations',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_recommendations.isEmpty)
          const Center(
            child: Text(
              'No recommendations available',
              style: TextStyle(fontSize: 16),
            ),
          )
        else
          ..._recommendations.map((recommendation) => _buildRecommendationCard(recommendation)),
      ],
    );
  }

  Widget _buildRecentAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, color: AppTheme.primaryColor, size: 24),
            const SizedBox(width: 8),
            const Text(
              '📊 Recent Disease Analysis',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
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
    final timestamp = analysis['timestamp'] ?? DateTime.now();
    
    Color severityColor;
    switch (severity.toLowerCase()) {
      case 'high':
        severityColor = Colors.red;
        break;
      case 'medium':
        severityColor = Colors.orange;
        break;
      case 'low':
        severityColor = Colors.yellow;
        break;
      default:
        severityColor = Colors.green;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: severityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    diseaseName.toUpperCase(),
                    style: TextStyle(
                      color: severityColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: severityColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(confidence * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Disease: $diseaseName',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Severity: $severity',
              style: TextStyle(
                fontSize: 14,
                color: severityColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (analysis['treatment'] != null) ...[
              const SizedBox(height: 8),
              Text(
                'Treatment: ${analysis['treatment']}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Analyzed: ${_formatTimestamp(timestamp)}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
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
      case 'low':
        priorityColor = Colors.green;
        break;
      default:
        priorityColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    recommendation['type'].toUpperCase(),
                    style: TextStyle(
                      color: priorityColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: priorityColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(recommendation['confidence'] * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              recommendation['title'],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              recommendation['description'],
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.priority_high,
                  color: priorityColor,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  'Priority: ${recommendation['priority'].toUpperCase()}',
                  style: TextStyle(
                    color: priorityColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Action implemented'),
                      ),
                    );
                  },
                  child: const Text('Implement'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAnalysisResult(Map<String, dynamic> result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              result['disease_type'] == 'healthy' ? Icons.check_circle : Icons.warning,
              color: result['disease_type'] == 'healthy' ? Colors.green : Colors.orange,
            ),
            const SizedBox(width: 8),
            const Text('Analysis Complete'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Detected: ${result['disease_name']}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Confidence: ${(result['confidence'] * 100).toInt()}%'),
            const SizedBox(height: 8),
            Text('Method: ${result['analysis_method']}'),
            const SizedBox(height: 16),
            const Text(
              'If this doesn\'t look right, you can manually select the disease:',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Accept'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showManualDiseaseSelection(result);
            },
            child: const Text('Override'),
          ),
        ],
      ),
    );
  }

  void _showManualDiseaseSelection(Map<String, dynamic> originalResult) {
    final diseases = [
      {'name': 'Healthy Plant', 'type': 'healthy'},
      {'name': 'Powdery Mildew', 'type': 'powdery_mildew'},
      {'name': 'Rust Disease', 'type': 'rust'},
      {'name': 'Blight Disease', 'type': 'blight'},
      {'name': 'Leaf Spot Disease', 'type': 'leaf_spot'},
      {'name': 'Anthracnose', 'type': 'anthracnose'},
      {'name': 'Downy Mildew', 'type': 'downy_mildew'},
      {'name': 'Bacterial Blight', 'type': 'bacterial_blight'},
      {'name': 'Viral Disease', 'type': 'virus'},
      {'name': 'Nutrient Deficiency', 'type': 'nutrient_deficiency'},
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Disease Manually'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: diseases.length,
            itemBuilder: (context, index) {
              final disease = diseases[index];
              return ListTile(
                title: Text(disease['name']!),
                trailing: disease['type'] == originalResult['disease_type']
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  _updateAnalysisResult(originalResult, disease['type']!);
                },
              );
            },
          ),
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

  void _updateAnalysisResult(Map<String, dynamic> originalResult, String newDiseaseType) {
    // Update the result with manual selection
    final updatedResult = Map<String, dynamic>.from(originalResult);
    updatedResult['disease_type'] = newDiseaseType;
    updatedResult['disease_name'] = _getDiseaseName(newDiseaseType);
    updatedResult['confidence'] = 0.9; // High confidence for manual selection
    updatedResult['analysis_method'] = 'manual_override';
    
    setState(() {
      _diseaseAnalysis.insert(0, updatedResult);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated to: ${updatedResult['disease_name']}'),
        backgroundColor: Colors.blue,
      ),
    );
  }

  String _getDiseaseName(String diseaseType) {
    switch (diseaseType) {
      case 'healthy':
        return 'Healthy Plant';
      case 'powdery_mildew':
        return 'Powdery Mildew';
      case 'rust':
        return 'Rust Disease';
      case 'blight':
        return 'Blight Disease';
      case 'leaf_spot':
        return 'Leaf Spot Disease';
      case 'anthracnose':
        return 'Anthracnose';
      case 'downy_mildew':
        return 'Downy Mildew';
      case 'bacterial_blight':
        return 'Bacterial Blight';
      case 'virus':
        return 'Viral Disease';
      case 'nutrient_deficiency':
        return 'Nutrient Deficiency';
      default:
        return 'Unknown Disease';
    }
  }

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is String) {
      return DateTime.parse(timestamp).toString().substring(0, 16);
    } else if (timestamp is DateTime) {
      return timestamp.toString().substring(0, 16);
    }
    return 'Unknown';
  }
}
