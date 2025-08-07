import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class CostOptimizationService {
  static final CostOptimizationService _instance = CostOptimizationService._internal();
  factory CostOptimizationService() => _instance;
  CostOptimizationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();

  // Initialize the service
  void initialize() {
    print('CostOptimizationService initialized');
  }

  // Get cost optimization recommendations
  Future<Map<String, dynamic>> getCostOptimizationRecommendations({
    required String fieldId,
    required Map<String, dynamic> fieldData,
  }) async {
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(seconds: 1));

      // Mock cost optimization data
      return {
        'totalCost': 15000.0,
        'optimizedCost': 12000.0,
        'savings': 3000.0,
        'savingsPercentage': 20.0,
        'recommendations': [
          {
            'type': 'fertilizer',
            'title': 'Optimize Fertilizer Usage',
            'description': 'Reduce fertilizer application by 15% based on soil analysis',
            'potentialSavings': 1200.0,
            'priority': 'high',
          },
          {
            'type': 'irrigation',
            'title': 'Improve Irrigation Efficiency',
            'description': 'Implement drip irrigation to reduce water costs',
            'potentialSavings': 800.0,
            'priority': 'medium',
          },
          {
            'type': 'pest_control',
            'title': 'Integrated Pest Management',
            'description': 'Use biological pest control methods to reduce chemical costs',
            'potentialSavings': 600.0,
            'priority': 'medium',
          },
          {
            'type': 'labor',
            'title': 'Optimize Labor Allocation',
            'description': 'Better scheduling can reduce labor costs by 10%',
            'potentialSavings': 400.0,
            'priority': 'low',
          },
        ],
        'costBreakdown': {
          'fertilizer': 4500.0,
          'irrigation': 3000.0,
          'pest_control': 2500.0,
          'labor': 3500.0,
          'equipment': 1500.0,
        },
        'optimizedBreakdown': {
          'fertilizer': 3300.0,
          'irrigation': 2200.0,
          'pest_control': 1900.0,
          'labor': 3100.0,
          'equipment': 1500.0,
        },
      };
    } catch (e) {
      print('Error getting cost optimization recommendations: $e');
      return {};
    }
  }

  // Calculate cost savings for a specific recommendation
  double calculateCostSavings({
    required String recommendationType,
    required Map<String, dynamic> currentData,
    required Map<String, dynamic> optimizedData,
  }) {
    try {
      final currentCost = currentData[recommendationType] ?? 0.0;
      final optimizedCost = optimizedData[recommendationType] ?? 0.0;
      return currentCost - optimizedCost;
    } catch (e) {
      print('Error calculating cost savings: $e');
      return 0.0;
    }
  }

  // Get historical cost data
  Future<List<Map<String, dynamic>>> getHistoricalCostData({
    required String fieldId,
    int months = 12,
  }) async {
    try {
      // Mock historical data
      final List<Map<String, dynamic>> historicalData = [];
      final now = DateTime.now();

      for (int i = months - 1; i >= 0; i--) {
        final date = DateTime(now.year, now.month - i, 1);
        historicalData.add({
          'month': date.month,
          'year': date.year,
          'totalCost': 12000.0 + (_random.nextDouble() * 3000),
          'fertilizerCost': 4000.0 + (_random.nextDouble() * 1000),
          'irrigationCost': 2500.0 + (_random.nextDouble() * 800),
          'pestControlCost': 2000.0 + (_random.nextDouble() * 600),
          'laborCost': 3000.0 + (_random.nextDouble() * 500),
          'equipmentCost': 500.0 + (_random.nextDouble() * 200),
        });
      }

      return historicalData;
    } catch (e) {
      print('Error getting historical cost data: $e');
      return [];
    }
  }

  // Generate cost optimization report
  Future<Map<String, dynamic>> generateCostReport({
    required String fieldId,
    required Map<String, dynamic> fieldData,
  }) async {
    try {
      final recommendations = await getCostOptimizationRecommendations(
        fieldId: fieldId,
        fieldData: fieldData,
      );

      final historicalData = await getHistoricalCostData(fieldId: fieldId);

      return {
        'fieldId': fieldId,
        'fieldName': fieldData['name'] ?? 'Unknown Field',
        'reportDate': DateTime.now().toIso8601String(),
        'recommendations': recommendations,
        'historicalData': historicalData,
        'summary': {
          'totalCurrentCost': recommendations['totalCost'] ?? 0.0,
          'totalOptimizedCost': recommendations['optimizedCost'] ?? 0.0,
          'totalSavings': recommendations['savings'] ?? 0.0,
          'savingsPercentage': recommendations['savingsPercentage'] ?? 0.0,
        },
      };
    } catch (e) {
      print('Error generating cost report: $e');
      return {};
    }
  }

  // Save cost optimization data to Firebase
  Future<void> saveCostOptimizationData({
    required String fieldId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore
          .collection('cost_optimization')
          .doc(fieldId)
          .set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error saving cost optimization data: $e');
    }
  }

  // Get cost trends analysis
  Future<Map<String, dynamic>> getCostTrendsAnalysis({
    required String fieldId,
    int months = 6,
  }) async {
    try {
      final historicalData = await getHistoricalCostData(
        fieldId: fieldId,
        months: months,
      );

      if (historicalData.isEmpty) return {};

      // Calculate trends
      final totalCosts = historicalData.map((d) => d['totalCost'] as double).toList();
      final avgCost = totalCosts.reduce((a, b) => a + b) / totalCosts.length;
      final trend = totalCosts.last > totalCosts.first ? 'increasing' : 'decreasing';

      return {
        'averageCost': avgCost,
        'trend': trend,
        'trendPercentage': ((totalCosts.last - totalCosts.first) / totalCosts.first * 100),
        'dataPoints': historicalData.length,
        'recommendations': _getTrendBasedRecommendations(trend, avgCost),
      };
    } catch (e) {
      print('Error getting cost trends analysis: $e');
      return {};
    }
  }

  List<Map<String, dynamic>> _getTrendBasedRecommendations(String trend, double avgCost) {
    if (trend == 'increasing') {
      return [
        {
          'title': 'Cost Control Measures',
          'description': 'Implement stricter cost control measures to reverse the increasing trend',
          'priority': 'high',
        },
        {
          'title': 'Review Input Costs',
          'description': 'Review and negotiate better prices for fertilizers and other inputs',
          'priority': 'medium',
        },
      ];
    } else {
      return [
        {
          'title': 'Maintain Current Practices',
          'description': 'Continue with current cost optimization practices',
          'priority': 'low',
        },
        {
          'title': 'Further Optimization',
          'description': 'Look for additional areas to reduce costs',
          'priority': 'medium',
        },
      ];
    }
  }
} 