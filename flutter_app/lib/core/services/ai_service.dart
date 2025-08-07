import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'weather_service.dart';
import 'field_service.dart';
import 'sensor_service.dart';

class AIService {
  static final AIService _instance = AIService._internal();
  factory AIService() => _instance;
  AIService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final WeatherService _weatherService = WeatherService();
  final FieldService _fieldService = FieldService();
  final SensorService _sensorService = SensorService();

  static const String _openaiApiKey = 'YOUR_OPENAI_API_KEY';
  static const String _openaiBaseUrl = 'https://api.openai.com/v1';

  Future<List<Map<String, dynamic>>> getRecommendations({
    String? userId,
    String? fieldId,
    String? cropType,
  }) async {
    try {
      final fields = await _fieldService.getFieldsStream().first;
      final filteredFields =
      fieldId != null ? fields.where((field) => field.id == fieldId).toList() : fields;
      final fieldMaps = filteredFields.map((field) => field.toMap()).toList();
      final weather = _weatherService.getCurrentWeather();
      final sensors = await _getSensorData(fieldId);

      final recommendations = await _generateAIRecommendations(
        fields: fieldMaps,
        weather: weather,
        sensors: sensors,
      );

      await _saveRecommendationsToFirebase(recommendations, userId);
      return recommendations;
    } catch (e) {
      print('Error getting AI recommendations: $e');
      return _getFallbackRecommendations();
    }
  }

  Stream<List<Map<String, dynamic>>> getRecommendationsStream({String? userId}) {
    return _firestore
        .collection('ai_recommendations')
        .where('userId', isEqualTo: userId ?? 'default')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          ...data,
          'timestamp': (data['timestamp'] as Timestamp).toDate(),
        };
      }).toList();
    });
  }

  Future<List<Map<String, dynamic>>> _generateAIRecommendations({
    required List<Map<String, dynamic>> fields,
    required Map<String, dynamic> weather,
    required List<Map<String, dynamic>> sensors,
  }) async {
    try {
      final contextData = _prepareContextData(fields, weather, sensors);
      final recommendations = await _simulateAIRecommendations(contextData);
      return recommendations;
    } catch (e) {
      print('Error generating AI recommendations: $e');
      return _getFallbackRecommendations();
    }
  }

  Map<String, dynamic> _prepareContextData(
      List<Map<String, dynamic>> fields,
      Map<String, dynamic> weather,
      List<Map<String, dynamic>> sensors,
      ) {
    return {
      'fields': fields,
      'weather': weather,
      'sensors': sensors,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  Future<List<Map<String, dynamic>>> _simulateAIRecommendations(
      Map<String, dynamic> contextData,
      ) async {
    final recommendations = <Map<String, dynamic>>[];
    final fields = contextData['fields'] as List<Map<String, dynamic>>;
    final weather = contextData['weather'] as Map<String, dynamic>;
    final sensors = contextData['sensors'] as List<Map<String, dynamic>>;

    for (final field in fields) {
      final fieldRecommendations = await _analyzeField(
        field: field,
        weather: weather,
        sensors: sensors,
      );
      recommendations.addAll(fieldRecommendations);
    }

    recommendations.addAll(await _analyzeWeather(weather, fields));
    recommendations.addAll(await _analyzeSensors(sensors, fields));

    recommendations.sort((a, b) {
      final priorityOrder = {'urgent': 0, 'high': 1, 'medium': 2, 'low': 3};
      final aPriority = priorityOrder[a['priority']] ?? 3;
      final bPriority = priorityOrder[b['priority']] ?? 3;
      return aPriority != bPriority
          ? aPriority.compareTo(bPriority)
          : (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime);
    });

    return recommendations;
  }

  Future<List<Map<String, dynamic>>> _analyzeField({
    required Map<String, dynamic> field,
    required Map<String, dynamic> weather,
    required List<Map<String, dynamic>> sensors,
  }) async {
    final recommendations = <Map<String, dynamic>>[];
    final soilMoisture = field['soilMoisture'] as double? ?? 0.0;
    final cropType = field['cropType'] as String? ?? '';
    final plantedDate = field['plantedDate'] as DateTime?;
    final pestAlert = field['pestAlert'] as bool? ?? false;
    final diseaseAlert = field['diseaseAlert'] as bool? ?? false;

    if (soilMoisture < 40) {
      recommendations.add({
        'type': 'irrigation',
        'title': 'Low Soil Moisture Alert',
        'message': 'Soil moisture in ${field['name']} is critically low.',
        'confidence': 0.95,
        'priority': 'urgent',
        'timestamp': DateTime.now(),
        'category': 'Water Management',
        'action': 'Schedule Irrigation',
        'fieldId': field['id'],
        'fieldName': field['name'],
      });
    }

    if (cropType.toLowerCase() == 'wheat' && plantedDate != null) {
      final days = DateTime.now().difference(plantedDate).inDays;
      if (days >= 30 && days <= 45) {
        recommendations.add({
          'type': 'fertilizer',
          'title': 'Wheat Fertilizer Application',
          'message': 'Apply NPK 20-20-20 at 250 kg/ha in ${field['name']}.',
          'confidence': 0.88,
          'priority': 'high',
          'timestamp': DateTime.now(),
          'category': 'Soil Management',
          'action': 'Apply Fertilizer',
          'fieldId': field['id'],
          'fieldName': field['name'],
        });
      }
    }

    if (pestAlert) {
      recommendations.add({
        'type': 'pest_control',
        'title': 'Pest Alert',
        'message': 'Pests detected in ${field['name']}.',
        'confidence': 0.92,
        'priority': 'urgent',
        'timestamp': DateTime.now(),
        'category': 'Pest Management',
        'action': 'Apply Treatment',
        'fieldId': field['id'],
        'fieldName': field['name'],
      });
    }

    if (diseaseAlert) {
      recommendations.add({
        'type': 'disease_prevention',
        'title': 'Disease Alert',
        'message': 'Disease symptoms in ${field['name']}.',
        'confidence': 0.89,
        'priority': 'high',
        'timestamp': DateTime.now(),
        'category': 'Disease Management',
        'action': 'Apply Fungicide',
        'fieldId': field['id'],
        'fieldName': field['name'],
      });
    }

    return recommendations;
  }

  Future<List<Map<String, dynamic>>> _analyzeWeather(
      Map<String, dynamic> weather,
      List<Map<String, dynamic>> fields,
      ) async {
    final recommendations = <Map<String, dynamic>>[];
    final temperature = weather['temperature'] as double? ?? 0.0;
    final humidity = weather['humidity'] as double? ?? 0.0;
    final windSpeed = weather['windSpeed'] as double? ?? 0.0;
    final condition = weather['condition'] as String? ?? '';

    if (temperature > 35) {
      recommendations.add({
        'type': 'weather_alert',
        'title': 'High Temperature Alert',
        'message': 'Extreme heat (${temperature.toStringAsFixed(1)}°C).',
        'confidence': 0.94,
        'priority': 'high',
        'timestamp': DateTime.now(),
        'category': 'Weather Response',
        'action': 'Adjust Irrigation',
      });
    }

    if (humidity > 85) {
      recommendations.add({
        'type': 'disease_prevention',
        'title': 'High Humidity Alert',
        'message': 'Humidity is high (${humidity.toStringAsFixed(1)}%).',
        'confidence': 0.87,
        'priority': 'medium',
        'timestamp': DateTime.now(),
        'category': 'Disease Management',
        'action': 'Apply Fungicide',
      });
    }

    if (windSpeed > 25) {
      recommendations.add({
        'type': 'weather_alert',
        'title': 'High Wind Alert',
        'message': 'Wind speed is ${windSpeed.toStringAsFixed(1)} km/h.',
        'confidence': 0.89,
        'priority': 'medium',
        'timestamp': DateTime.now(),
        'category': 'Weather Response',
        'action': 'Secure Equipment',
      });
    }

    if (condition.toLowerCase().contains('rain')) {
      recommendations.add({
        'type': 'irrigation',
        'title': 'Rain Expected',
        'message': 'Rain forecasted, adjust irrigation.',
        'confidence': 0.85,
        'priority': 'medium',
        'timestamp': DateTime.now(),
        'category': 'Water Management',
        'action': 'Adjust Schedule',
      });
    }

    return recommendations;
  }

  Future<List<Map<String, dynamic>>> _analyzeSensors(
      List<Map<String, dynamic>> sensors,
      List<Map<String, dynamic>> fields,
      ) async {
    final recommendations = <Map<String, dynamic>>[];

    for (final sensor in sensors) {
      final type = sensor['type'] ?? '';
      final value = sensor['value'] ?? 0.0;
      final fieldId = sensor['fieldId'];
      final field = fields.firstWhere((f) => f['id'] == fieldId, orElse: () => {});

      if (type == 'soil_ph' && value < 5.5) {
        recommendations.add({
          'type': 'soil_management',
          'title': 'Low Soil pH',
          'message': 'Soil is acidic in ${field['name'] ?? 'field'}.',
          'confidence': 0.93,
          'priority': 'high',
          'timestamp': DateTime.now(),
          'action': 'Apply Lime',
        });
      }
    }

    return recommendations;
  }

  Future<List<Map<String, dynamic>>> _getSensorData(String? fieldId) async {
    try {
      Query query = _firestore.collection('sensors');
      if (fieldId != null) {
        query = query.where('fieldId', isEqualTo: fieldId);
      }
      final snapshot = await query.get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error getting sensor data: $e');
      return [];
    }
  }

  Future<void> _saveRecommendationsToFirebase(
      List<Map<String, dynamic>> recommendations,
      String? userId,
      ) async {
    try {
      final batch = _firestore.batch();
      for (final recommendation in recommendations) {
        final docRef = _firestore.collection('ai_recommendations').doc();
        batch.set(docRef, {
          ...recommendation,
          'userId': userId ?? 'default',
          'timestamp': Timestamp.fromDate(recommendation['timestamp'] as DateTime),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      print('Error saving recommendations to Firebase: $e');
    }
  }

  List<Map<String, dynamic>> _getFallbackRecommendations() {
    return [
      {
        'type': 'system_alert',
        'title': 'AI Service Unavailable',
        'message': 'Please check your connection.',
        'confidence': 0.0,
        'priority': 'low',
        'timestamp': DateTime.now(),
        'category': 'System',
        'action': 'Retry',
      }
    ];
  }

  Future<Map<String, dynamic>> getHistoricalInsights({String? fieldId}) async {
    try {
      final historicalData = await _getHistoricalData(fieldId);
      return {
        'accuracy': 0.92,
        'totalRecommendations': historicalData.length,
        'trends': [],
        'topRecommendations': [],
      };
    } catch (e) {
      print('Error getting historical insights: $e');
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> _getHistoricalData(String? fieldId) async {
    try {
      Query query = _firestore.collection('ai_recommendations');
      if (fieldId != null) {
        query = query.where('fieldId', isEqualTo: fieldId);
      }
      final snapshot =
      await query.orderBy('timestamp', descending: true).limit(100).get();
      return snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();
    } catch (e) {
      print('Error getting historical data: $e');
      return [];
    }
  }
}

class WeatherService {
  getCurrentWeather() {}
}
