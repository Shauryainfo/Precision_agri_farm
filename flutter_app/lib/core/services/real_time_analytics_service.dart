import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'real_time_field_service.dart';

class RealTimeAnalyticsService {
  static final RealTimeAnalyticsService _instance = RealTimeAnalyticsService._internal();
  factory RealTimeAnalyticsService() => _instance;
  RealTimeAnalyticsService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final RealTimeFieldService _fieldService = RealTimeFieldService();
  
  // Stream controllers for real-time analytics
  final StreamController<Map<String, dynamic>> _analyticsController = 
      StreamController<Map<String, dynamic>>.broadcast();
  
  // Analytics calculation timer
  Timer? _analyticsTimer;
  final Random _random = Random();

  // Current analytics data
  Map<String, dynamic> _currentAnalytics = {
    'totalRevenue': 0.0,
    'netProfit': 0.0,
    'totalYield': 0.0,
    'avgYieldPerHa': 0.0,
    'totalArea': 0.0,
    'activeFields': 0,
    'totalFields': 0,
    'cropDistribution': {},
    'monthlyTrends': {},
    'alerts': [],
    'performanceMetrics': {},
    'lastUpdated': DateTime.now(),
  };

  // Initialize analytics service
  void initialize() {
    _startAnalyticsCalculation();
    _loadAnalyticsFromFirestore();
  }

  // Start real-time analytics calculation
  void _startAnalyticsCalculation() {
    _analyticsTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _calculateAnalytics();
    });
  }

  // Calculate analytics based on field data
  void _calculateAnalytics() {
    final fields = _fieldService.getCurrentFields();
    
    if (fields.isEmpty) return;

    // Calculate basic metrics
    double totalArea = 0.0;
    double totalYield = 0.0;
    double totalRevenue = 0.0;
    double totalCost = 0.0;
    int activeFields = 0;
    Map<String, int> cropDistribution = {};
    List<Map<String, dynamic>> alerts = [];

    // Process each field
    for (final field in fields) {
      final area = field['area'] as double;
      final yield = field['yield'] as double;
      final status = field['status'] as String;
      final cropType = field['cropType'] as String;
      final sensorData = field['sensorData'] as Map<String, dynamic>;

      // Area calculations
      totalArea += area;

      // Yield calculations
      totalYield += yield * area;

      // Revenue calculations (based on crop type and market prices)
      final revenue = _calculateRevenue(cropType, yield, area);
      totalRevenue += revenue;

      // Cost calculations
      final cost = _calculateCost(cropType, area, sensorData);
      totalCost += cost;

      // Active fields count
      if (status == 'Active') {
        activeFields++;
      }

      // Crop distribution
      cropDistribution[cropType] = (cropDistribution[cropType] ?? 0) + 1;

      // Check for alerts
      if (field['pestAlert'] == true) {
        alerts.add({
          'type': 'pest_alert',
          'fieldId': field['id'],
          'message': 'Pest infestation detected in ${field['name']}',
          'severity': 'high',
          'timestamp': DateTime.now(),
        });
      }

      if (field['diseaseAlert'] == true) {
        alerts.add({
          'type': 'disease_alert',
          'fieldId': field['id'],
          'message': 'Disease detected in ${field['name']}',
          'severity': 'medium',
          'timestamp': DateTime.now(),
        });
      }
    }

    // Calculate performance metrics
    final avgYieldPerHa = totalArea > 0 ? totalYield / totalArea : 0.0;
    final netProfit = totalRevenue - totalCost;
    final profitMargin = totalRevenue > 0 ? (netProfit / totalRevenue) * 100 : 0.0;

    // Update current analytics
    _currentAnalytics = {
      'totalRevenue': totalRevenue,
      'netProfit': netProfit,
      'totalYield': totalYield,
      'avgYieldPerHa': avgYieldPerHa,
      'totalArea': totalArea,
      'activeFields': activeFields,
      'totalFields': fields.length,
      'cropDistribution': cropDistribution,
      'alerts': alerts,
      'performanceMetrics': {
        'profitMargin': profitMargin,
        'yieldEfficiency': avgYieldPerHa,
        'fieldUtilization': fields.length > 0 ? (activeFields / fields.length) * 100 : 0.0,
        'costPerHectare': totalArea > 0 ? totalCost / totalArea : 0.0,
        'revenuePerHectare': totalArea > 0 ? totalRevenue / totalArea : 0.0,
      },
      'lastUpdated': DateTime.now(),
    };

    // Broadcast updates
    _analyticsController.add(_currentAnalytics);
  }

  // Calculate revenue based on crop type and yield
  double _calculateRevenue(String cropType, double yield, double area) {
    final marketPrices = {
      'wheat': 2000.0, // ₹ per ton
      'rice': 1800.0,
      'cotton': 5000.0,
      'sugarcane': 300.0,
      'maize': 1500.0,
      'pulses': 4000.0,
      'vegetables': 8000.0,
      'fruits': 12000.0,
    };

    final price = marketPrices[cropType.toLowerCase()] ?? 2000.0;
    return yield * area * price;
  }

  // Calculate cost based on crop type and sensor data
  double _calculateCost(String cropType, double area, Map<String, dynamic> sensorData) {
    // Base costs per hectare for different crops
    final baseCosts = {
      'wheat': 25000.0,
      'rice': 30000.0,
      'cotton': 35000.0,
      'sugarcane': 20000.0,
      'maize': 22000.0,
      'pulses': 28000.0,
      'vegetables': 40000.0,
      'fruits': 50000.0,
    };

    final baseCost = baseCosts[cropType.toLowerCase()] ?? 25000.0;
    
    // Adjust cost based on sensor data
    double costMultiplier = 1.0;
    
    // Soil moisture adjustments
    final soilMoisture = sensorData['soilMoisture'] as double? ?? 0.5;
    if (soilMoisture < 0.3) {
      costMultiplier += 0.1; // Irrigation needed
    }
    
    // Temperature adjustments
    final temperature = sensorData['temperature'] as double? ?? 25.0;
    if (temperature > 35.0 || temperature < 10.0) {
      costMultiplier += 0.05; // Climate stress
    }
    
    // pH adjustments
    final soilPh = sensorData['soilPh'] as double? ?? 6.5;
    if (soilPh < 5.5 || soilPh > 7.5) {
      costMultiplier += 0.08; // Soil amendment needed
    }

    return baseCost * area * costMultiplier;
  }

  // Get real-time analytics stream
  Stream<Map<String, dynamic>> getAnalyticsStream() {
    return _analyticsController.stream;
  }

  // Get current analytics data
  Map<String, dynamic> getCurrentAnalytics() {
    return Map.from(_currentAnalytics);
  }

  // Load analytics from Firestore
  Future<void> _loadAnalyticsFromFirestore() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('analytics')
          .doc('current')
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        _currentAnalytics = Map<String, dynamic>.from(data);
        _analyticsController.add(_currentAnalytics);
      }
    } catch (e) {
      print('Error loading analytics from Firestore: $e');
    }
  }

  // Save analytics to Firestore
  Future<void> _saveAnalyticsToFirestore() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) return;

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('analytics')
          .doc('current')
          .set(_currentAnalytics);
    } catch (e) {
      print('Error saving analytics to Firestore: $e');
    }
  }

  // Dispose resources
  void dispose() {
    _analyticsTimer?.cancel();
    _analyticsController.close();
  }
} 