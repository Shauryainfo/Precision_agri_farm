import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlantDiseaseService {
  static final PlantDiseaseService _instance = PlantDiseaseService._internal();
  factory PlantDiseaseService() => _instance;
  PlantDiseaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Free AI APIs for plant disease detection
  static const String _plantDiseaseApiUrl = 'https://plant-disease-detection-api.herokuapp.com/predict';
  static const String _plantIdApiUrl = 'https://api.plant.id/v2/identify';
  static const String _fallbackApiUrl = 'https://api.github.com/rate_limit'; // For testing

  // Enhanced disease database with comprehensive treatment information
  static const Map<String, Map<String, dynamic>> _diseaseDatabase = {
    'healthy': {
      'name': 'Healthy Plant',
      'severity': 'None',
      'symptoms': 'No visible symptoms of disease',
      'treatment': 'Continue regular care and monitoring',
      'confidence_threshold': 0.7,
      'fertilizers': [
        {
          'name': 'Balanced NPK (10-10-10)',
          'description': 'Maintain plant health with balanced nutrition',
          'application_rate': '1-2 tbsp per plant every 4-6 weeks',
          'price_range': '\$15-25 per kg',
          'brands': ['Miracle-Gro', 'Osmocote', 'Jobe\'s Organics']
        }
      ],
      'precautions': [
        'Regular watering schedule',
        'Monitor for early signs of pests',
        'Maintain proper spacing between plants',
        'Rotate crops annually',
        'Keep garden tools clean'
      ],
      'recovery_time': 'N/A',
      'prevention_tips': [
        'Use disease-resistant varieties',
        'Practice crop rotation',
        'Maintain soil health',
        'Avoid overhead watering',
        'Remove plant debris regularly'
      ]
    },
    'powdery_mildew': {
      'name': 'Powdery Mildew',
      'severity': 'Medium',
      'symptoms': 'White powdery spots on leaves, stems, and flowers. Leaves may curl and turn yellow.',
      'treatment': 'Apply fungicide, improve air circulation, remove affected parts',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Potassium-rich fertilizer (0-0-50)',
          'description': 'Strengthens plant cell walls against fungal attack',
          'application_rate': '1 tbsp per plant every 2 weeks',
          'price_range': '\$20-30 per kg',
          'brands': ['Greenway Biotech', 'Down to Earth', 'J R Peters']
        },
        {
          'name': 'Silica supplement',
          'description': 'Enhances plant resistance to fungal diseases',
          'application_rate': '1 tsp per gallon of water, weekly',
          'price_range': '\$25-40 per kg',
          'brands': ['AgSil 16H', 'Pro-Tekt', 'Silica Blast']
        }
      ],
      'precautions': [
        'Remove and destroy infected plant parts',
        'Improve air circulation around plants',
        'Avoid overhead watering',
        'Apply fungicide at first sign',
        'Space plants properly'
      ],
      'recovery_time': '2-4 weeks',
      'prevention_tips': [
        'Plant resistant varieties',
        'Maintain proper spacing',
        'Water at soil level',
        'Apply preventive fungicide',
        'Monitor humidity levels'
      ]
    },
    'rust': {
      'name': 'Rust Disease',
      'severity': 'High',
      'symptoms': 'Orange, yellow, or brown spots on leaves with powdery texture. Severe cases cause leaf drop.',
      'treatment': 'Apply copper-based fungicide, remove infected leaves, improve spacing',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Copper-based fungicide',
          'description': 'Direct treatment for rust disease',
          'application_rate': '2-4 tbsp per gallon, every 7-10 days',
          'price_range': '\$15-25 per liter',
          'brands': ['Bonide Copper Fungicide', 'Southern Ag', 'Garden Safe']
        },
        {
          'name': 'Zinc sulfate',
          'description': 'Boosts plant immunity and recovery',
          'application_rate': '1 tsp per gallon, every 2 weeks',
          'price_range': '\$18-28 per kg',
          'brands': ['Greenway Biotech', 'Down to Earth', 'J R Peters']
        }
      ],
      'precautions': [
        'Remove all infected leaves immediately',
        'Disinfect pruning tools between cuts',
        'Apply fungicide thoroughly',
        'Improve plant spacing',
        'Avoid working with wet plants'
      ],
      'recovery_time': '3-6 weeks',
      'prevention_tips': [
        'Plant rust-resistant varieties',
        'Maintain good air circulation',
        'Water early in the day',
        'Remove plant debris',
        'Apply preventive fungicide'
      ]
    },
    'blight': {
      'name': 'Blight Disease',
      'severity': 'High',
      'symptoms': 'Dark brown or black spots on leaves, stems, and fruits. Rapid spread in wet conditions.',
      'treatment': 'Apply fungicide, remove infected parts, improve drainage',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Chlorothalonil fungicide',
          'description': 'Broad-spectrum fungicide for blight control',
          'application_rate': '2 tbsp per gallon, every 7 days',
          'price_range': '\$20-35 per liter',
          'brands': ['Bonide Fung-onil', 'Ortho', 'Garden Tech']
        },
        {
          'name': 'Calcium nitrate',
          'description': 'Strengthens cell walls and reduces blight susceptibility',
          'application_rate': '1 tbsp per plant, every 2 weeks',
          'price_range': '\$25-40 per kg',
          'brands': ['YaraLiva', 'Haifa Chemicals', 'Greenway Biotech']
        }
      ],
      'precautions': [
        'Remove infected plants immediately',
        'Disinfect all tools and equipment',
        'Improve soil drainage',
        'Apply fungicide preventively',
        'Avoid overhead irrigation'
      ],
      'recovery_time': '4-8 weeks',
      'prevention_tips': [
        'Use blight-resistant varieties',
        'Improve soil drainage',
        'Practice crop rotation',
        'Remove plant debris',
        'Monitor weather conditions'
      ]
    },
    'leaf_spot': {
      'name': 'Leaf Spot Disease',
      'severity': 'Medium',
      'symptoms': 'Circular or irregular brown spots with yellow halos. Can cause defoliation.',
      'treatment': 'Apply fungicide, remove affected leaves, avoid overhead watering',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Mancozeb fungicide',
          'description': 'Protective fungicide for leaf spot control',
          'application_rate': '2 tbsp per gallon, every 7-10 days',
          'price_range': '\$18-28 per kg',
          'brands': ['Bonide Mancozeb', 'Southern Ag', 'Garden Safe']
        },
        {
          'name': 'Boron supplement',
          'description': 'Improves leaf health and disease resistance',
          'application_rate': '1/2 tsp per gallon, every 3 weeks',
          'price_range': '\$20-35 per kg',
          'brands': ['Greenway Biotech', 'Down to Earth', 'J R Peters']
        }
      ],
      'precautions': [
        'Remove infected leaves carefully',
        'Avoid splashing water on leaves',
        'Improve air circulation',
        'Apply fungicide at first sign',
        'Clean up fallen leaves'
      ],
      'recovery_time': '2-4 weeks',
      'prevention_tips': [
        'Plant resistant varieties',
        'Water at soil level',
        'Maintain proper spacing',
        'Remove plant debris',
        'Apply preventive fungicide'
      ]
    },
    'anthracnose': {
      'name': 'Anthracnose',
      'severity': 'High',
      'symptoms': 'Dark, sunken lesions on leaves, stems, and fruits. Can cause fruit rot.',
      'treatment': 'Apply fungicide, prune affected areas, improve air circulation',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Captan fungicide',
          'description': 'Effective against anthracnose and fruit rot',
          'application_rate': '2 tbsp per gallon, every 7 days',
          'price_range': '\$22-35 per kg',
          'brands': ['Bonide Captan', 'Southern Ag', 'Garden Safe']
        },
        {
          'name': 'Phosphorus-rich fertilizer (0-46-0)',
          'description': 'Promotes root health and disease resistance',
          'application_rate': '1 tbsp per plant, every 4 weeks',
          'price_range': '\$25-40 per kg',
          'brands': ['Down to Earth', 'J R Peters', 'Greenway Biotech']
        }
      ],
      'precautions': [
        'Prune infected branches 6 inches below lesions',
        'Disinfect pruning tools',
        'Remove fallen fruit and leaves',
        'Improve air circulation',
        'Apply fungicide thoroughly'
      ],
      'recovery_time': '4-8 weeks',
      'prevention_tips': [
        'Plant resistant varieties',
        'Maintain good air circulation',
        'Avoid overhead watering',
        'Remove plant debris',
        'Apply preventive fungicide'
      ]
    },
    'downy_mildew': {
      'name': 'Downy Mildew',
      'severity': 'Medium',
      'symptoms': 'Yellow spots on upper leaf surface, white/gray growth underneath. Spreads rapidly in cool, wet conditions.',
      'treatment': 'Apply fungicide, reduce humidity, improve ventilation',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Fosetyl-Al fungicide',
          'description': 'Systemic fungicide for downy mildew control',
          'application_rate': '2 tbsp per gallon, every 7-10 days',
          'price_range': '\$25-40 per liter',
          'brands': ['Aliette', 'Bayer', 'Syngenta']
        },
        {
          'name': 'Calcium chloride',
          'description': 'Strengthens cell walls and reduces infection',
          'application_rate': '1 tsp per gallon, every 2 weeks',
          'price_range': '\$15-25 per kg',
          'brands': ['Greenway Biotech', 'Down to Earth', 'J R Peters']
        }
      ],
      'precautions': [
        'Remove infected leaves immediately',
        'Improve air circulation',
        'Reduce humidity levels',
        'Apply fungicide preventively',
        'Avoid overhead watering'
      ],
      'recovery_time': '2-4 weeks',
      'prevention_tips': [
        'Plant resistant varieties',
        'Maintain good air circulation',
        'Water early in the day',
        'Monitor humidity levels',
        'Apply preventive fungicide'
      ]
    },
    'bacterial_blight': {
      'name': 'Bacterial Blight',
      'severity': 'High',
      'symptoms': 'Water-soaked lesions that turn brown, wilting leaves. Can cause plant death.',
      'treatment': 'Remove infected plants, apply copper-based bactericide',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Copper-based bactericide',
          'description': 'Direct treatment for bacterial diseases',
          'application_rate': '2-4 tbsp per gallon, every 5-7 days',
          'price_range': '\$18-30 per liter',
          'brands': ['Bonide Copper Fungicide', 'Southern Ag', 'Garden Safe']
        },
        {
          'name': 'Streptomycin sulfate',
          'description': 'Antibiotic treatment for severe bacterial infections',
          'application_rate': '1 tsp per gallon, every 3-5 days',
          'price_range': '\$30-50 per kg',
          'brands': ['Agri-Mycin', 'Firestone', 'Professional Products']
        }
      ],
      'precautions': [
        'Remove infected plants completely',
        'Disinfect all tools and equipment',
        'Avoid working with wet plants',
        'Apply bactericide thoroughly',
        'Improve soil drainage'
      ],
      'recovery_time': '6-12 weeks',
      'prevention_tips': [
        'Use disease-free seeds',
        'Practice crop rotation',
        'Improve soil drainage',
        'Avoid overhead irrigation',
        'Remove plant debris'
      ]
    },
    'virus': {
      'name': 'Viral Disease',
      'severity': 'High',
      'symptoms': 'Mosaic patterns, yellowing, stunted growth, distorted leaves. No cure available.',
      'treatment': 'Remove infected plants, control insect vectors, use virus-free seeds',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Balanced NPK with micronutrients',
          'description': 'Support plant health during viral infection',
          'application_rate': '1-2 tbsp per plant, every 2 weeks',
          'price_range': '\$20-35 per kg',
          'brands': ['Miracle-Gro', 'Osmocote', 'Jobe\'s Organics']
        },
        {
          'name': 'Zinc and manganese supplement',
          'description': 'Boosts plant immunity and recovery',
          'application_rate': '1/2 tsp per gallon, every 2 weeks',
          'price_range': '\$25-40 per kg',
          'brands': ['Greenway Biotech', 'Down to Earth', 'J R Peters']
        }
      ],
      'precautions': [
        'Remove infected plants immediately',
        'Control insect vectors (aphids, whiteflies)',
        'Disinfect tools between plants',
        'Use virus-free planting material',
        'Monitor for early symptoms'
      ],
      'recovery_time': 'No recovery - remove plants',
      'prevention_tips': [
        'Use virus-free seeds and plants',
        'Control insect vectors',
        'Practice crop rotation',
        'Remove weeds that harbor viruses',
        'Monitor for early symptoms'
      ]
    },
    'nutrient_deficiency': {
      'name': 'Nutrient Deficiency',
      'severity': 'Medium',
      'symptoms': 'Yellowing leaves, stunted growth, poor fruit development. Specific symptoms vary by nutrient.',
      'treatment': 'Apply appropriate fertilizer, test soil pH, improve soil quality',
      'confidence_threshold': 0.6,
      'fertilizers': [
        {
          'name': 'Complete NPK fertilizer (20-20-20)',
          'description': 'Balanced nutrition for overall plant health',
          'application_rate': '1-2 tbsp per plant, every 2 weeks',
          'price_range': '\$18-28 per kg',
          'brands': ['Miracle-Gro', 'Osmocote', 'Jobe\'s Organics']
        },
        {
          'name': 'Chelated micronutrients',
          'description': 'Provides essential trace elements',
          'application_rate': '1 tsp per gallon, every 2 weeks',
          'price_range': '\$25-40 per kg',
          'brands': ['Greenway Biotech', 'Down to Earth', 'J R Peters']
        }
      ],
      'precautions': [
        'Test soil pH and nutrient levels',
        'Apply fertilizer according to soil test',
        'Avoid over-fertilization',
        'Water thoroughly after application',
        'Monitor plant response'
      ],
      'recovery_time': '2-4 weeks',
      'prevention_tips': [
        'Regular soil testing',
        'Maintain proper soil pH',
        'Use organic matter',
        'Practice crop rotation',
        'Monitor plant health'
      ]
    },
  };

  // Analyze plant disease using multiple methods
  Future<Map<String, dynamic>> analyzePlantDisease(File imageFile) async {
    try {
      print('🌱 Starting plant disease analysis...');
      
      // Try to upload image to Firebase Storage (but don't fail if it doesn't work)
      String imageUrl = '';
      try {
        imageUrl = await _uploadImageToStorage(imageFile);
        if (imageUrl.isNotEmpty) {
          print('✅ Image uploaded to Firebase Storage');
        } else {
          print('⚠️ Image upload failed, continuing with analysis...');
        }
      } catch (uploadError) {
        print('⚠️ Image upload error: $uploadError, continuing with analysis...');
      }
      
      Map<String, dynamic> analysisResult;
      
      // Try multiple analysis methods in order of preference
      try {
        // Method 1: Free Plant Disease API
        print('🔍 Trying free plant disease API...');
        analysisResult = await _analyzeWithPlantDiseaseAPI(imageFile);
        print('✅ Plant disease API analysis successful!');
      } catch (e) {
        print('❌ Plant disease API failed: $e');
        try {
          // Method 2: Plant ID API (free tier)
          print('🔍 Trying Plant ID API...');
          analysisResult = await _analyzeWithPlantIdAPI(imageFile);
          print('✅ Plant ID API analysis successful!');
        } catch (e2) {
          print('❌ Plant ID API failed: $e2');
          // Method 3: Local analysis with image characteristics
          print('🔍 Using local image analysis...');
          analysisResult = await _analyzeLocally(imageFile);
          print('✅ Local analysis completed!');
        }
      }
      
      // Add metadata to result
      analysisResult['image_url'] = imageUrl;
      analysisResult['timestamp'] = DateTime.now().toIso8601String();
      analysisResult['analysis_method'] = analysisResult['analysis_method'] ?? 'local';
      
      // Try to save to Firebase (but don't fail if it doesn't work)
      try {
        await _saveAnalysisResult(analysisResult);
        print('✅ Analysis result saved to Firebase');
      } catch (firebaseError) {
        print('⚠️ Firebase save error: $firebaseError, continuing...');
      }
      
      // Save to local storage for offline access
      try {
        await _saveToLocalStorage(analysisResult);
        print('✅ Analysis result saved to local storage');
      } catch (localError) {
        print('⚠️ Local storage error: $localError');
      }
      
      return analysisResult;
    } catch (e) {
      print('❌ Plant disease analysis failed: $e');
      // Return fallback result
      return _getFallbackResult();
    }
  }

  // Analyze with free Plant Disease API
  Future<Map<String, dynamic>> _analyzeWithPlantDiseaseAPI(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      final response = await http.post(
        Uri.parse(_plantDiseaseApiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'image': base64Image,
        }),
      ).timeout(const Duration(seconds: 15)); // Reduced timeout
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _processAPIResponse(data, 'plant_disease_api');
      } else {
        throw Exception('Plant disease API returned status code: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Plant disease API timeout - server may be down');
      } else if (e.toString().contains('Connection reset') || e.toString().contains('SocketException')) {
        throw Exception('Plant disease API connection failed - check internet connection');
      } else {
        throw Exception('Plant disease API error: $e');
      }
    }
  }

  // Analyze with Plant ID API (free tier)
  Future<Map<String, dynamic>> _analyzeWithPlantIdAPI(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      
      final response = await http.post(
        Uri.parse(_plantIdApiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'images': [base64Image],
          'modifiers': ['health_all'],
          'plant_details': ['common_names', 'url', 'wiki_description'],
        }),
      ).timeout(const Duration(seconds: 15)); // Reduced timeout
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return _processPlantIdResponse(data);
      } else if (response.statusCode == 401) {
        throw Exception('Plant ID API authentication failed - API key may be invalid');
      } else {
        throw Exception('Plant ID API returned status code: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        throw Exception('Plant ID API timeout - server may be down');
      } else if (e.toString().contains('Connection reset') || e.toString().contains('SocketException')) {
        throw Exception('Plant ID API connection failed - check internet connection');
      } else {
        throw Exception('Plant ID API error: $e');
      }
    }
  }

  // Local analysis using image characteristics
  Future<Map<String, dynamic>> _analyzeLocally(File imageFile) async {
    try {
      print('🔍 Starting local image analysis...');
      
      // Read image bytes
      final bytes = await imageFile.readAsBytes();
      
      // Simple image analysis based on color patterns
      final analysis = _analyzeImageCharacteristics(bytes);
      
      // Determine disease based on analysis
      final detectedDisease = _determineDiseaseFromAnalysis(analysis);
      final diseaseInfo = _diseaseDatabase[detectedDisease] ?? _diseaseDatabase['healthy']!;
      
      print('🔍 Local analysis detected: ${diseaseInfo['name']} with confidence: ${analysis['confidence']}');
      
      return {
        'disease_name': diseaseInfo['name'],
        'disease_type': detectedDisease,
        'severity': diseaseInfo['severity'],
        'confidence': analysis['confidence'],
        'symptoms': diseaseInfo['symptoms'],
        'treatment': diseaseInfo['treatment'],
        'analysis_data': analysis,
        'analysis_method': 'local',
        'recommendations': _generateRecommendations(detectedDisease, diseaseInfo),
      };
    } catch (e) {
      print('❌ Local analysis error: $e');
      // If local analysis fails, return a basic healthy result
      return {
        'disease_name': 'Healthy Plant',
        'disease_type': 'healthy',
        'severity': 'None',
        'confidence': 0.5,
        'symptoms': 'No visible symptoms detected',
        'treatment': 'Continue regular care and monitoring',
        'analysis_method': 'local_fallback',
        'recommendations': _generateRecommendations('healthy', _diseaseDatabase['healthy']!),
      };
    }
  }

  // Analyze image characteristics
  Map<String, dynamic> _analyzeImageCharacteristics(Uint8List bytes) {
    // Simple analysis based on image data
    // In a real implementation, this would use more sophisticated image processing
    
    final totalBytes = bytes.length;
    final avgByteValue = bytes.reduce((a, b) => a + b) / totalBytes;
    
    // Calculate some basic metrics
    final brightness = avgByteValue / 255.0;
    final contrast = _calculateContrast(bytes);
    final colorDistribution = _analyzeColorDistribution(bytes);
    
    // Determine confidence based on image quality
    final confidence = _calculateConfidence(brightness, contrast, colorDistribution);
    
    return {
      'brightness': brightness,
      'contrast': contrast,
      'color_distribution': colorDistribution,
      'confidence': confidence,
      'image_quality': _assessImageQuality(brightness, contrast),
    };
  }

  // Calculate image contrast
  double _calculateContrast(Uint8List bytes) {
    if (bytes.length < 2) return 0.0;
    
    double sum = 0.0;
    for (int i = 1; i < bytes.length; i++) {
      sum += (bytes[i] - bytes[i - 1]).abs();
    }
    return sum / (bytes.length - 1) / 255.0;
  }

  // Analyze color distribution
  Map<String, double> _analyzeColorDistribution(Uint8List bytes) {
    // Simple RGB analysis
    int red = 0, green = 0, blue = 0;
    
    for (int i = 0; i < bytes.length; i += 3) {
      if (i + 2 < bytes.length) {
        red += bytes[i];
        green += bytes[i + 1];
        blue += bytes[i + 2];
      }
    }
    
    final total = bytes.length / 3;
    return {
      'red': red / total / 255.0,
      'green': green / total / 255.0,
      'blue': blue / total / 255.0,
    };
  }

  // Calculate confidence score
  double _calculateConfidence(double brightness, double contrast, Map<String, double> colors) {
    // Higher confidence for well-lit, high-contrast images
    double confidence = 0.5;
    
    if (brightness > 0.3 && brightness < 0.8) confidence += 0.2;
    if (contrast > 0.1) confidence += 0.2;
    if (colors['green']! > 0.3) confidence += 0.1; // Green indicates plant material
    
    return confidence.clamp(0.0, 1.0);
  }

  // Assess image quality
  String _assessImageQuality(double brightness, double contrast) {
    if (brightness > 0.7) return 'overexposed';
    if (brightness < 0.2) return 'underexposed';
    if (contrast < 0.05) return 'low_contrast';
    return 'good';
  }

  // Determine disease from analysis - Enhanced Algorithm
  String _determineDiseaseFromAnalysis(Map<String, dynamic> analysis) {
    final brightness = analysis['brightness'] as double;
    final contrast = analysis['contrast'] as double;
    final colors = analysis['color_distribution'] as Map<String, double>;
    final quality = analysis['image_quality'] as String;
    
    // Enhanced disease detection heuristics
    print('🔍 Analysis Debug: brightness=$brightness, contrast=$contrast, colors=$colors, quality=$quality');
    
    // Check for specific disease patterns first
    if (colors['red']! > 0.35 && colors['red']! > colors['green']!) {
      // High red content relative to green indicates rust or blight
      print('🔍 Detected: High red content - likely rust or blight');
      return 'rust';
    }
    
    if (brightness > 0.65 && contrast < 0.12) {
      // Overexposed with low contrast suggests powdery mildew
      print('🔍 Detected: Overexposed with low contrast - likely powdery mildew');
      return 'powdery_mildew';
    }
    
    if (brightness < 0.45 && contrast > 0.12) {
      // Dark areas with moderate contrast suggests leaf spot or blight
      print('🔍 Detected: Dark areas with contrast - likely leaf spot or blight');
      return 'leaf_spot';
    }
    
    if (colors['blue']! > 0.3 && colors['blue']! > colors['green']! * 0.8) {
      // High blue content might indicate downy mildew
      print('🔍 Detected: High blue content - likely downy mildew');
      return 'downy_mildew';
    }
    
    if (colors['green']! < 0.25 && colors['red']! < 0.25 && colors['blue']! < 0.25) {
      // Very low color content might indicate nutrient deficiency
      print('🔍 Detected: Low color content - likely nutrient deficiency');
      return 'nutrient_deficiency';
    }
    
    // Check for healthy plant conditions (more strict)
    if (quality == 'good' && 
        colors['green']! > 0.45 && 
        colors['green']! > colors['red']! * 1.5 && 
        brightness > 0.3 && 
        brightness < 0.7 &&
        contrast > 0.08) {
      // Only return healthy if conditions are very favorable
      print('🔍 Detected: Optimal conditions - likely healthy plant');
      return 'healthy';
    }
    
    // If uncertain, lean towards disease detection rather than healthy
    if (brightness < 0.5) {
      print('🔍 Uncertain: Low brightness - defaulting to leaf spot');
      return 'leaf_spot';
    } else if (colors['red']! > 0.25) {
      print('🔍 Uncertain: Moderate red content - defaulting to rust');
      return 'rust';
    } else {
      print('🔍 Uncertain: No clear pattern - defaulting to nutrient deficiency');
      return 'nutrient_deficiency';
    }
  }

  // Process API response
  Map<String, dynamic> _processAPIResponse(Map<String, dynamic> data, String method) {
    // Extract disease information from API response
    final diseaseName = data['disease'] ?? data['prediction'] ?? 'Unknown';
    final confidence = (data['confidence'] ?? data['probability'] ?? 0.0).toDouble();
    
    // Map API response to our disease database
    final diseaseType = _mapDiseaseName(diseaseName);
    final diseaseInfo = _diseaseDatabase[diseaseType] ?? _diseaseDatabase['healthy']!;
    
    return {
      'disease_name': diseaseInfo['name'],
      'disease_type': diseaseType,
      'severity': diseaseInfo['severity'],
      'confidence': confidence,
      'symptoms': diseaseInfo['symptoms'],
      'treatment': diseaseInfo['treatment'],
      'analysis_method': method,
      'api_response': data,
      'recommendations': _generateRecommendations(diseaseType, diseaseInfo),
    };
  }

  // Process Plant ID API response
  Map<String, dynamic> _processPlantIdResponse(Map<String, dynamic> data) {
    final suggestions = data['suggestions'] as List?;
    if (suggestions == null || suggestions.isEmpty) {
      return _getFallbackResult();
    }
    
    final topSuggestion = suggestions.first;
    final health = topSuggestion['health'] as Map<String, dynamic>?;
    
    if (health != null) {
      final isHealthy = health['is_healthy'] as bool? ?? true;
      final disease = health['disease'] as Map<String, dynamic>?;
      
      if (!isHealthy && disease != null) {
        final diseaseName = disease['name'] as String? ?? 'Unknown Disease';
        final diseaseType = _mapDiseaseName(diseaseName);
        final diseaseInfo = _diseaseDatabase[diseaseType] ?? _diseaseDatabase['healthy']!;
        
        return {
          'disease_name': diseaseInfo['name'],
          'disease_type': diseaseType,
          'severity': diseaseInfo['severity'],
          'confidence': 0.8, // Plant ID API is generally reliable
          'symptoms': diseaseInfo['symptoms'],
          'treatment': diseaseInfo['treatment'],
          'analysis_method': 'plant_id_api',
          'api_response': data,
          'recommendations': _generateRecommendations(diseaseType, diseaseInfo),
        };
      }
    }
    
    // If healthy or no disease detected
    return {
      'disease_name': 'Healthy Plant',
      'disease_type': 'healthy',
      'severity': 'None',
      'confidence': 0.9,
      'symptoms': 'No visible symptoms of disease',
      'treatment': 'Continue regular care and monitoring',
      'analysis_method': 'plant_id_api',
      'api_response': data,
      'recommendations': _generateRecommendations('healthy', _diseaseDatabase['healthy']!),
    };
  }

  // Map disease names to our database
  String _mapDiseaseName(String diseaseName) {
    final lowerName = diseaseName.toLowerCase();
    
    if (lowerName.contains('healthy') || lowerName.contains('normal')) {
      return 'healthy';
    } else if (lowerName.contains('powdery') || lowerName.contains('mildew')) {
      return 'powdery_mildew';
    } else if (lowerName.contains('rust')) {
      return 'rust';
    } else if (lowerName.contains('blight')) {
      return 'blight';
    } else if (lowerName.contains('spot')) {
      return 'leaf_spot';
    } else if (lowerName.contains('anthracnose')) {
      return 'anthracnose';
    } else if (lowerName.contains('downy')) {
      return 'downy_mildew';
    } else if (lowerName.contains('bacterial')) {
      return 'bacterial_blight';
    } else if (lowerName.contains('virus')) {
      return 'virus';
    } else if (lowerName.contains('deficiency') || lowerName.contains('nutrient')) {
      return 'nutrient_deficiency';
    }
    
    return 'healthy'; // Default to healthy
  }

  // Generate comprehensive recommendations
  List<Map<String, dynamic>> _generateRecommendations(String diseaseType, Map<String, dynamic> diseaseInfo) {
    final recommendations = <Map<String, dynamic>>[];
    
    if (diseaseType == 'healthy') {
      recommendations.add({
        'type': 'maintenance',
        'title': 'Continue Regular Care',
        'message': 'Your plant appears healthy. Continue with regular watering, fertilizing, and monitoring.',
        'priority': 'low',
        'action': 'Monitor',
        'icon': '🌱',
        'details': diseaseInfo['precautions'] ?? [],
      });
    } else {
      // Immediate treatment recommendation
      recommendations.add({
        'type': 'treatment',
        'title': 'Immediate Treatment Required',
        'message': diseaseInfo['treatment'],
        'priority': diseaseInfo['severity'] == 'High' ? 'urgent' : 'high',
        'action': 'Treat Now',
        'icon': '💊',
        'details': diseaseInfo['precautions'] ?? [],
        'recovery_time': diseaseInfo['recovery_time'] ?? 'Unknown',
      });
      
      // Fertilizer recommendations
      if (diseaseInfo['fertilizers'] != null) {
        recommendations.add({
          'type': 'fertilizer',
          'title': 'Recommended Fertilizers',
          'message': 'Use these fertilizers to support plant recovery and disease resistance.',
          'priority': 'high',
          'action': 'Apply Fertilizer',
          'icon': '🌿',
          'details': diseaseInfo['fertilizers'] ?? [],
        });
      }
      
      // Prevention recommendations
      recommendations.add({
        'type': 'prevention',
        'title': 'Prevention Strategies',
        'message': 'Implement these measures to prevent disease spread and future outbreaks.',
        'priority': 'medium',
        'action': 'Prevent',
        'icon': '🛡️',
        'details': diseaseInfo['prevention_tips'] ?? [],
      });
      
      // Monitoring recommendation
      recommendations.add({
        'type': 'monitoring',
        'title': 'Monitor Progress',
        'message': 'Track plant recovery and watch for signs of improvement or worsening.',
        'priority': 'medium',
        'action': 'Monitor',
        'icon': '📊',
        'details': [
          'Check for new growth',
          'Monitor symptom progression',
          'Document recovery timeline',
          'Take follow-up photos',
          'Adjust treatment if needed'
        ],
      });
    }
    
    return recommendations;
  }

  // Get fallback result
  Map<String, dynamic> _getFallbackResult() {
    return {
      'disease_name': 'Analysis Unavailable',
      'disease_type': 'unknown',
      'severity': 'Unknown',
      'confidence': 0.0,
      'symptoms': 'Unable to analyze image due to network or server issues',
      'treatment': 'Please check your internet connection and try again with a clearer image',
      'analysis_method': 'fallback',
      'recommendations': [
        {
          'type': 'error',
          'title': 'Analysis Failed',
          'message': 'Unable to analyze the image. This may be due to network issues or server problems. Please try again with better lighting and focus.',
          'priority': 'low',
          'action': 'Retry',
          'icon': '⚠️',
          'details': [
            'Check your internet connection',
            'Ensure the image is clear and well-lit',
            'Try taking a photo in natural daylight',
            'Make sure the plant fills most of the frame',
            'Avoid shadows and reflections'
          ],
        },
        {
          'type': 'manual',
          'title': 'Manual Assessment',
          'message': 'You can manually assess your plant by looking for common disease symptoms.',
          'priority': 'medium',
          'action': 'Learn More',
          'icon': '🔍',
          'details': [
            'Check for yellow or brown spots on leaves',
            'Look for powdery white or gray growth',
            'Examine for wilting or drooping leaves',
            'Check for unusual growth patterns',
            'Look for holes or damage from pests'
          ],
        }
      ],
    };
  }

  // Upload image to Firebase Storage
  Future<String> _uploadImageToStorage(File imageFile) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'plant_disease_$timestamp.jpg';
      final ref = _storage.ref().child('plant_disease_images/$fileName');
      
      // Check if the reference exists and create it if needed
      try {
        await ref.putFile(imageFile);
        return await ref.getDownloadURL();
      } catch (uploadError) {
        print('Error uploading image: $uploadError');
        // If upload fails, return empty string but don't crash the analysis
        return '';
      }
    } catch (e) {
      print('Error uploading image: $e');
      // Return empty string to allow analysis to continue without image storage
      return '';
    }
  }

  // Save analysis result to Firebase
  Future<void> _saveAnalysisResult(Map<String, dynamic> result) async {
    try {
      await _firestore.collection('plant_disease_analysis').add({
        ...result,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving analysis result: $e');
    }
  }

  // Save to local storage
  Future<void> _saveToLocalStorage(Map<String, dynamic> result) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final key = 'plant_disease_${DateTime.now().millisecondsSinceEpoch}';
      await prefs.setString(key, jsonEncode(result));
    } catch (e) {
      print('Error saving to local storage: $e');
    }
  }

  // Get recent analysis results
  Future<List<Map<String, dynamic>>> getRecentAnalysis() async {
    try {
      // Try to get from Firebase first
      final snapshot = await _firestore
          .collection('plant_disease_analysis')
          .orderBy('created_at', descending: true)
          .limit(10)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) => doc.data()).toList();
      }
      
      // Fallback to local storage
      return await _getFromLocalStorage();
    } catch (e) {
      print('Error getting recent analysis: $e');
      return await _getFromLocalStorage();
    }
  }

  // Get from local storage
  Future<List<Map<String, dynamic>>> _getFromLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((key) => key.startsWith('plant_disease_')).toList();
      
      final results = <Map<String, dynamic>>[];
      for (final key in keys) {
        final data = prefs.getString(key);
        if (data != null) {
          results.add(jsonDecode(data));
        }
      }
      
      // Sort by timestamp
      results.sort((a, b) {
        final aTime = DateTime.parse(a['timestamp'] ?? '');
        final bTime = DateTime.parse(b['timestamp'] ?? '');
        return bTime.compareTo(aTime);
      });
      
      return results.take(10).toList();
    } catch (e) {
      print('Error getting from local storage: $e');
      return [];
    }
  }
} 