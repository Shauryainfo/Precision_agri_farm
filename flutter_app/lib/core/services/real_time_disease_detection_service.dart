import 'dart:io';
import 'dart:typed_data';
import 'package:image/image.dart' as img;

class RealTimeDiseaseDetectionService {
  static final RealTimeDiseaseDetectionService _instance = RealTimeDiseaseDetectionService._internal();
  factory RealTimeDiseaseDetectionService() => _instance;
  RealTimeDiseaseDetectionService._internal();

  // Disease patterns and their characteristics
  final Map<String, Map<String, dynamic>> _diseasePatterns = {
    'leaf_blight': {
      'name': 'Leaf Blight',
      'symptoms': ['brown_spots', 'yellow_edges', 'wilting'],
      'severity': 'High',
      'treatment': 'Apply Mancozeb fungicide (2.5g/L water). Remove infected leaves immediately.',
      'prevention': 'Avoid overhead watering, ensure good air circulation.',
      'fertilizer': 'NPK 20-20-20 with micronutrients',
      'harvest_advice': 'Harvest early if disease is severe. Destroy infected plants.',
    },
    'powdery_mildew': {
      'name': 'Powdery Mildew',
      'symptoms': ['white_powder', 'curled_leaves', 'stunted_growth'],
      'severity': 'Medium',
      'treatment': 'Apply fungicide containing azoxystrobin. Improve air circulation.',
      'prevention': 'Avoid overhead irrigation, use resistant varieties.',
      'fertilizer': 'NPK 15-15-15 with calcium',
      'harvest_advice': 'Can harvest normally, but monitor closely.',
    },
    'rust_disease': {
      'name': 'Rust Disease',
      'symptoms': ['orange_spots', 'reddish_pustules', 'leaf_drop'],
      'severity': 'Medium',
      'treatment': 'Apply Azoxystrobin fungicide if infection is severe.',
      'prevention': 'Plant resistant varieties, avoid late planting.',
      'fertilizer': 'NPK 20-20-20 with zinc',
      'harvest_advice': 'Monitor yield impact, harvest normally.',
    },
    'nutrient_deficiency': {
      'name': 'Nutrient Deficiency',
      'symptoms': ['yellow_leaves', 'stunted_growth', 'poor_color'],
      'severity': 'Medium',
      'treatment': 'Apply balanced fertilizer based on soil test results.',
      'prevention': 'Regular soil testing, balanced fertilization.',
      'fertilizer': 'NPK 20-20-20 balanced fertilizer',
      'harvest_advice': 'Address deficiency before harvest for optimal yield.',
    },
    'healthy': {
      'name': 'Healthy',
      'symptoms': ['green_leaves', 'good_growth', 'normal_color'],
      'severity': 'None',
      'treatment': 'No treatment needed. Continue current management practices.',
      'prevention': 'Maintain current practices, regular monitoring.',
      'fertilizer': 'Continue current fertilization schedule.',
      'harvest_advice': 'Harvest when crops are mature and ready.',
    },
  };

  // Real-time disease detection
  Future<Map<String, dynamic>> detectDiseaseRealTime(File imageFile) async {
    try {
      // Load and analyze image
      final imageBytes = await imageFile.readAsBytes();
      final image = img.decodeImage(imageBytes);
      
      if (image == null) {
        throw Exception('Failed to decode image');
      }

      // Analyze image characteristics
      final analysis = _analyzeImageCharacteristics(image);
      
      // Determine disease based on analysis
      final detectedDisease = _determineDisease(analysis);
      final remedy = _diseasePatterns[detectedDisease]!;
      
      // Calculate confidence based on analysis
      final confidence = _calculateConfidence(analysis, detectedDisease);
      
      return {
        'status': confidence > 0.7 ? 'success' : 'warning',
        'overall_condition': remedy['name'],
        'confidence': confidence,
        'detected_disease': detectedDisease,
        'analysis_data': analysis,
        'recommendations': [
          {
            'type': detectedDisease == 'healthy' ? 'maintenance' : 'disease_control',
            'title': 'Disease Detection: ${remedy['name']}',
            'message': '${remedy['name']} detected. ${remedy['treatment']}',
            'priority': remedy['severity'] == 'High' ? 'urgent' : 'high',
            'action': detectedDisease == 'healthy' ? 'Continue Monitoring' : 'Apply Treatment',
            'confidence': confidence,
          }
        ],
        'disease_detection': {
          'detected': detectedDisease != 'healthy',
          'diseases': [
            {
              'name': remedy['name'],
              'severity': remedy['severity'],
              'affected_area': 'Detected in image',
              'treatment': remedy['treatment'],
              'symptoms': remedy['symptoms'],
            }
          ],
          'confidence': confidence,
        },
        'nutrient_analysis': {
          'nitrogen': _analyzeNutrientLevel(analysis, 'nitrogen'),
          'phosphorus': _analyzeNutrientLevel(analysis, 'phosphorus'),
          'potassium': _analyzeNutrientLevel(analysis, 'potassium'),
          'recommendations': remedy['fertilizer'],
        },
        'harvest_recommendation': {
          'ready_for_harvest': _isReadyForHarvest(analysis),
          'estimated_days': _estimateHarvestDays(analysis),
          'recommendation': remedy['harvest_advice'],
        },
        'fertilizer_recommendation': {
          'needed': detectedDisease != 'healthy',
          'type': remedy['fertilizer'],
          'amount': _calculateFertilizerAmount(analysis),
          'reason': 'Based on disease detection and crop health analysis',
        },
        'pest_analysis': {
          'pests_detected': _detectPests(analysis),
          'pests': _identifyPests(analysis),
          'recommendation': _getPestRecommendation(analysis),
        },
        'water_analysis': {
          'moisture_level': _analyzeMoistureLevel(analysis),
          'irrigation_needed': _needsIrrigation(analysis),
          'recommendation': _getWaterRecommendation(analysis),
        },
        'treatment_details': {
          'immediate_action': remedy['treatment'],
          'prevention': remedy['prevention'],
          'fertilizer': remedy['fertilizer'],
          'harvest_advice': remedy['harvest_advice'],
        },
      };
    } catch (e) {
      print('Error in real-time disease detection: $e');
      return _getFallbackResult();
    }
  }

  // Analyze image characteristics
  Map<String, dynamic> _analyzeImageCharacteristics(img.Image image) {
    final width = image.width;
    final height = image.height;
    final totalPixels = width * height;
    
    int redPixels = 0, greenPixels = 0, bluePixels = 0;
    int yellowPixels = 0, brownPixels = 0, whitePixels = 0;
    int darkPixels = 0, brightPixels = 0;
    
    // Analyze each pixel
    for (int y = 0; y < height; y++) {
      for (int x = 0; x < width; x++) {
        final pixel = image.getPixel(x, y);
        final r = pixel.r;
        final g = pixel.g;
        final b = pixel.b;
        
        // Color analysis
        if (r > g && r > b) redPixels++;
        if (g > r && g > b) greenPixels++;
        if (b > r && b > g) bluePixels++;
        
        // Yellow detection (high red + green, low blue)
        if (r > 150 && g > 150 && b < 100) yellowPixels++;
        
        // Brown detection (moderate red, low green, very low blue)
        if (r > 100 && r < 200 && g < 100 && b < 50) brownPixels++;
        
        // White detection (high values in all channels)
        if (r > 200 && g > 200 && b > 200) whitePixels++;
        
        // Brightness analysis
        final brightness = (r + g + b) / 3;
        if (brightness < 50) darkPixels++;
        if (brightness > 200) brightPixels++;
      }
    }
    
    // Calculate percentages
    final greenPercentage = greenPixels / totalPixels;
    final yellowPercentage = yellowPixels / totalPixels;
    final brownPercentage = brownPixels / totalPixels;
    final whitePercentage = whitePixels / totalPixels;
    final darkPercentage = darkPixels / totalPixels;
    final brightPercentage = brightPixels / totalPixels;
    
    return {
      'green_percentage': greenPercentage,
      'yellow_percentage': yellowPercentage,
      'brown_percentage': brownPercentage,
      'white_percentage': whitePercentage,
      'dark_percentage': darkPercentage,
      'bright_percentage': brightPercentage,
      'overall_health': greenPercentage,
      'disease_indicators': {
        'yellow_spots': yellowPercentage > 0.1,
        'brown_spots': brownPercentage > 0.05,
        'white_powder': whitePercentage > 0.15,
        'wilting': darkPercentage > 0.3,
      },
    };
  }

  // Determine disease based on analysis
  String _determineDisease(Map<String, dynamic> analysis) {
    final indicators = analysis['disease_indicators'] as Map<String, dynamic>;
    final greenPercentage = analysis['green_percentage'] as double;
    
    // Check for specific disease patterns
    if (indicators['white_powder']) {
      return 'powdery_mildew';
    } else if (indicators['brown_spots']) {
      return 'leaf_blight';
    } else if (indicators['yellow_spots']) {
      return 'rust_disease';
    } else if (greenPercentage < 0.6) {
      return 'nutrient_deficiency';
    } else {
      return 'healthy';
    }
  }

  // Calculate confidence based on analysis
  double _calculateConfidence(Map<String, dynamic> analysis, String disease) {
    double confidence = 0.5; // Base confidence
    
    final indicators = analysis['disease_indicators'] as Map<String, dynamic>;
    
    switch (disease) {
      case 'powdery_mildew':
        if (indicators['white_powder']) confidence += 0.4;
        break;
      case 'leaf_blight':
        if (indicators['brown_spots']) confidence += 0.4;
        break;
      case 'rust_disease':
        if (indicators['yellow_spots']) confidence += 0.4;
        break;
      case 'nutrient_deficiency':
        final greenPercentage = analysis['green_percentage'] as double;
        if (greenPercentage < 0.6) confidence += 0.3;
        break;
      case 'healthy':
        final greenPercentage = analysis['green_percentage'] as double;
        if (greenPercentage > 0.7) confidence += 0.4;
        break;
    }
    
    return confidence.clamp(0.0, 1.0);
  }

  // Analyze nutrient levels
  String _analyzeNutrientLevel(Map<String, dynamic> analysis, String nutrient) {
    final greenPercentage = analysis['green_percentage'] as double;
    
    if (greenPercentage > 0.8) return 'Optimal';
    if (greenPercentage > 0.6) return 'Good';
    if (greenPercentage > 0.4) return 'Low';
    return 'Deficient';
  }

  // Check if ready for harvest
  bool _isReadyForHarvest(Map<String, dynamic> analysis) {
    final greenPercentage = analysis['green_percentage'] as double;
    final yellowPercentage = analysis['yellow_percentage'] as double;
    
    // Harvest ready if good green coverage and some yellowing (maturity)
    return greenPercentage > 0.6 && yellowPercentage > 0.05;
  }

  // Estimate harvest days
  int? _estimateHarvestDays(Map<String, dynamic> analysis) {
    final greenPercentage = analysis['green_percentage'] as double;
    
    if (greenPercentage > 0.8) return 30;
    if (greenPercentage > 0.6) return 15;
    if (greenPercentage > 0.4) return 45;
    return null;
  }

  // Calculate fertilizer amount
  String _calculateFertilizerAmount(Map<String, dynamic> analysis) {
    final greenPercentage = analysis['green_percentage'] as double;
    
    if (greenPercentage < 0.4) return '300 kg/ha';
    if (greenPercentage < 0.6) return '250 kg/ha';
    return '200 kg/ha';
  }

  // Detect pests
  bool _detectPests(Map<String, dynamic> analysis) {
    final indicators = analysis['disease_indicators'] as Map<String, dynamic>;
    return indicators['yellow_spots'] || indicators['brown_spots'];
  }

  // Identify pests
  List<Map<String, dynamic>> _identifyPests(Map<String, dynamic> analysis) {
    final indicators = analysis['disease_indicators'] as Map<String, dynamic>;
    final pests = <Map<String, dynamic>>[];
    
    if (indicators['yellow_spots']) {
      pests.add({
        'name': 'Aphids',
        'severity': 'Medium',
        'treatment': 'Apply insecticide containing imidacloprid',
      });
    }
    
    if (indicators['brown_spots']) {
      pests.add({
        'name': 'Spider Mites',
        'severity': 'High',
        'treatment': 'Apply miticide and improve humidity',
      });
    }
    
    return pests;
  }

  // Get pest recommendation
  String _getPestRecommendation(Map<String, dynamic> analysis) {
    if (_detectPests(analysis)) {
      return 'Apply recommended pest control treatment immediately.';
    }
    return 'No pest issues detected. Continue regular monitoring.';
  }

  // Analyze moisture level
  String _analyzeMoistureLevel(Map<String, dynamic> analysis) {
    final darkPercentage = analysis['dark_percentage'] as double;
    
    if (darkPercentage > 0.4) return 'High';
    if (darkPercentage > 0.2) return 'Good';
    return 'Low';
  }

  // Check if irrigation is needed
  bool _needsIrrigation(Map<String, dynamic> analysis) {
    final darkPercentage = analysis['dark_percentage'] as double;
    return darkPercentage < 0.2;
  }

  // Get water recommendation
  String _getWaterRecommendation(Map<String, dynamic> analysis) {
    if (_needsIrrigation(analysis)) {
      return 'Irrigation needed. Apply water to maintain soil moisture.';
    }
    return 'Soil moisture is adequate. Maintain current irrigation schedule.';
  }

  // Get fallback result
  Map<String, dynamic> _getFallbackResult() {
    return {
      'status': 'error',
      'overall_condition': 'Analysis Failed',
      'confidence': 0.0,
      'recommendations': [
        {
          'type': 'system_error',
          'title': 'Real-time Analysis Failed',
          'message': 'Unable to analyze image. Please try again.',
          'priority': 'low',
          'action': 'Retry Analysis',
          'confidence': 0.0,
        }
      ],
      'disease_detection': {
        'detected': false,
        'diseases': [],
        'confidence': 0.0,
      },
      'nutrient_analysis': {
        'nitrogen': 'Unknown',
        'phosphorus': 'Unknown',
        'potassium': 'Unknown',
        'recommendations': 'Analysis failed. Please retry.',
      },
      'harvest_recommendation': {
        'ready_for_harvest': false,
        'estimated_days': null,
        'recommendation': 'Unable to determine harvest readiness.',
      },
      'fertilizer_recommendation': {
        'needed': false,
        'type': null,
        'amount': null,
        'reason': 'Analysis failed. Please retry.',
      },
      'pest_analysis': {
        'pests_detected': false,
        'pests': [],
        'recommendation': 'Unable to detect pests due to analysis failure.',
      },
      'water_analysis': {
        'moisture_level': 'Unknown',
        'irrigation_needed': false,
        'recommendation': 'Unable to determine water needs.',
      },
    };
  }
} 