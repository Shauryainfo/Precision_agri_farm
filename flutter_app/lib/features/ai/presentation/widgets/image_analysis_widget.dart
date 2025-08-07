import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/image_analysis_service.dart';
import 'package:intl/intl.dart';

class ImageAnalysisWidget extends StatefulWidget {
  final String fieldId;
  final String fieldName;
  final String? cropType;

  const ImageAnalysisWidget({
    super.key,
    required this.fieldId,
    required this.fieldName,
    this.cropType,
  });

  @override
  State<ImageAnalysisWidget> createState() => _ImageAnalysisWidgetState();
}

class _ImageAnalysisWidgetState extends State<ImageAnalysisWidget> {
  final ImageAnalysisService _imageAnalysisService = ImageAnalysisService();
  
  File? _selectedImage;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisResult;
  List<Map<String, dynamic>> _analysisHistory = [];

  @override
  void initState() {
    super.initState();
    _loadAnalysisHistory();
  }

  Future<void> _loadAnalysisHistory() async {
    try {
      final history = await _imageAnalysisService.getAnalysisHistory(widget.fieldId);
      setState(() {
        _analysisHistory = history;
      });
    } catch (e) {
      print('Error loading analysis history: $e');
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final File? image = await _imageAnalysisService.pickImageFromCamera();
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
        await _analyzeImage();
      }
    } catch (e) {
      _showErrorSnackBar('Error picking image from camera: $e');
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final File? image = await _imageAnalysisService.pickImageFromGallery();
      if (image != null) {
        setState(() {
          _selectedImage = image;
        });
        await _analyzeImage();
      }
    } catch (e) {
      _showErrorSnackBar('Error picking image from gallery: $e');
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final result = await _imageAnalysisService.analyzeFarmImage(
        imageFile: _selectedImage!,
        fieldId: widget.fieldId,
        fieldName: widget.fieldName,
        cropType: widget.cropType,
      );

      setState(() {
        _analysisResult = result;
        _isAnalyzing = false;
      });

      // Reload analysis history
      await _loadAnalysisHistory();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Image analysis completed for ${widget.fieldName}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isAnalyzing = false;
      });
      _showErrorSnackBar('Error analyzing image: $e');
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);

    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.camera_alt,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  'AI Image Analysis',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                const Spacer(),
                if (_analysisHistory.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_analysisHistory.length}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Upload a photo of your farm to get AI-powered analysis and recommendations for ${widget.fieldName}.',
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            
            // Image upload section
            if (_selectedImage == null) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _isAnalyzing ? null : _pickImageFromCamera,
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Take Photo'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isAnalyzing ? null : _pickImageFromGallery,
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Selected image preview
              Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isAnalyzing ? null : _analyzeImage,
                      child: _isAnalyzing
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text('Analyzing...'),
                              ],
                            )
                          : const Text('Analyze Image'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _isAnalyzing ? null : () {
                      setState(() {
                        _selectedImage = null;
                        _analysisResult = null;
                      });
                    },
                    child: const Text('Change'),
                  ),
                ],
              ),
            ],

            // Analysis result
            if (_analysisResult != null) ...[
              const SizedBox(height: 20),
              _buildAnalysisResult(isDarkMode),
            ],

            // Analysis history
            if (_analysisHistory.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildAnalysisHistory(isDarkMode),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysisResult(bool isDarkMode) {
    final status = _analysisResult!['status'] as String? ?? 'unknown';
    final overallCondition = _analysisResult!['overall_condition'] as String? ?? 'Unknown';
    final confidence = _analysisResult!['confidence'] as double? ?? 0.0;
    final recommendations = _analysisResult!['recommendations'] as List<dynamic>? ?? [];

    Color statusColor;
    IconData statusIcon;
    
    switch (status) {
      case 'good':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'warning':
        statusColor = Colors.orange;
        statusIcon = Icons.warning;
        break;
      case 'critical':
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case 'success':
        statusColor = Colors.blue;
        statusIcon = Icons.thumb_up;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analysis Result',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      'Overall Condition: $overallCondition',
                      style: TextStyle(
                        fontSize: 14,
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(confidence * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Detailed analysis sections
          _buildAnalysisSection('Disease Detection', _analysisResult!['disease_detection'], isDarkMode),
          const SizedBox(height: 8),
          _buildAnalysisSection('Nutrient Analysis', _analysisResult!['nutrient_analysis'], isDarkMode),
          const SizedBox(height: 8),
          _buildAnalysisSection('Harvest Recommendation', _analysisResult!['harvest_recommendation'], isDarkMode),
          const SizedBox(height: 8),
          _buildAnalysisSection('Fertilizer Recommendation', _analysisResult!['fertilizer_recommendation'], isDarkMode),
          const SizedBox(height: 8),
          _buildAnalysisSection('Pest Analysis', _analysisResult!['pest_analysis'], isDarkMode),
          const SizedBox(height: 8),
          _buildAnalysisSection('Water Analysis', _analysisResult!['water_analysis'], isDarkMode),
          
          // Recommendations
          if (recommendations.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'AI Recommendations:',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            ...recommendations.map((rec) => _buildRecommendationCard(rec, isDarkMode)).toList(),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalysisSection(String title, Map<String, dynamic> data, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          ...data.entries.map((entry) => Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              '${entry.key}: ${entry.value}',
              style: TextStyle(
                fontSize: 11,
                color: isDarkMode ? Colors.white54 : Colors.grey[600],
              ),
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(Map<String, dynamic> recommendation, bool isDarkMode) {
    final priority = recommendation['priority'] as String? ?? 'medium';
    final confidence = recommendation['confidence'] as double? ?? 0.0;
    
    Color priorityColor;
    IconData priorityIcon;
    
    switch (priority) {
      case 'urgent':
        priorityColor = Colors.red;
        priorityIcon = Icons.priority_high;
        break;
      case 'high':
        priorityColor = Colors.orange;
        priorityIcon = Icons.warning;
        break;
      case 'medium':
        priorityColor = Colors.blue;
        priorityIcon = Icons.info;
        break;
      default:
        priorityColor = Colors.green;
        priorityIcon = Icons.check_circle;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(width: 3, color: priorityColor),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(priorityIcon, color: priorityColor, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  recommendation['title'] ?? 'Recommendation',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: priorityColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${(confidence * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: priorityColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            recommendation['message'] ?? 'No message available',
            style: TextStyle(
              fontSize: 12,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _handleRecommendationAction(recommendation),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: priorityColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  child: Text(
                    recommendation['action'] ?? 'Take Action',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisHistory(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Analysis History',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 12),
        ..._analysisHistory.take(3).map((analysis) => _buildHistoryCard(analysis, isDarkMode)).toList(),
        if (_analysisHistory.length > 3)
          TextButton(
            onPressed: () => _showFullHistory(),
            child: Text('View All ${_analysisHistory.length} Analyses'),
          ),
      ],
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> analysis, bool isDarkMode) {
    final status = analysis['status'] as String? ?? 'unknown';
    final overallCondition = analysis['overall_condition'] as String? ?? 'Unknown';
    final timestamp = analysis['timestamp'] as DateTime? ?? DateTime.now();
    
    Color statusColor;
    IconData statusIcon;
    
    switch (status) {
      case 'good':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        break;
      case 'warning':
        statusColor = Colors.orange;
        statusIcon = Icons.warning;
        break;
      case 'critical':
        statusColor = Colors.red;
        statusIcon = Icons.error;
        break;
      case 'success':
        statusColor = Colors.blue;
        statusIcon = Icons.thumb_up;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
        border: Border(
          left: BorderSide(width: 3, color: statusColor),
        ),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  overallCondition,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  DateFormat('MMM dd, yyyy HH:mm').format(timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDarkMode ? Colors.white54 : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showAnalysisDetails(analysis),
            icon: Icon(
              Icons.info_outline,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  void _handleRecommendationAction(Map<String, dynamic> recommendation) {
    final action = recommendation['action'] as String? ?? 'Take Action';
    final title = recommendation['title'] as String? ?? 'Recommendation';
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(recommendation['message'] ?? 'Action required'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Action taken: $action'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(action),
          ),
        ],
      ),
    );
  }

  void _showAnalysisDetails(Map<String, dynamic> analysis) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Analysis Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Overall Condition: ${analysis['overall_condition']}'),
              Text('Confidence: ${(analysis['confidence'] ?? 0.0) * 100}%'),
              const SizedBox(height: 16),
              Text('Disease Detection: ${analysis['disease_detection']?['detected'] ?? false ? 'Yes' : 'No'}'),
              Text('Pest Detection: ${analysis['pest_analysis']?['pests_detected'] ?? false ? 'Yes' : 'No'}'),
              Text('Fertilizer Needed: ${analysis['fertilizer_recommendation']?['needed'] ?? false ? 'Yes' : 'No'}'),
              Text('Ready for Harvest: ${analysis['harvest_recommendation']?['ready_for_harvest'] ?? false ? 'Yes' : 'No'}'),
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

  void _showFullHistory() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Analysis History'),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: ListView.builder(
            itemCount: _analysisHistory.length,
            itemBuilder: (context, index) {
              final analysis = _analysisHistory[index];
              final themeProvider = Provider.of<ThemeProvider>(context);
              final isDarkMode = themeProvider.isDarkModeActive(context);
              return _buildHistoryCard(analysis, isDarkMode);
            },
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
} 