import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RealTimeFieldService {
  static final RealTimeFieldService _instance = RealTimeFieldService._internal();
  factory RealTimeFieldService() => _instance;
  RealTimeFieldService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Stream controllers for real-time updates
  final Map<String, StreamController<Map<String, dynamic>>> _fieldControllers = {};
  final StreamController<List<Map<String, dynamic>>> _allFieldsController = 
      StreamController<List<Map<String, dynamic>>>.broadcast();

  // Real-time data generation
  Timer? _dataUpdateTimer;
  final Random _random = Random();

  // Field data with real-time simulation
  List<Map<String, dynamic>> _fields = [
    {
      'id': '1',
      'name': 'Field A - North Section',
      'location': 'North Farm',
      'area': 25.5,
      'areaUnit': 'ha',
      'cropType': 'Wheat',
      'cropVariety': 'HD 2967',
      'status': 'Active',
      'plantedDate': DateTime.now().subtract(const Duration(days: 45)),
      'expectedHarvest': DateTime.now().add(const Duration(days: 75)),
      'soilType': 'Loamy',
      'soilPh': 6.8,
      'soilMoisture': 75.2,
      'temperature': 28.5,
      'humidity': 65.0,
      'irrigationType': 'Drip',
      'lastIrrigation': DateTime.now().subtract(const Duration(days: 2)),
      'fertilizerApplied': 'NPK 20-20-20',
      'lastFertilizer': DateTime.now().subtract(const Duration(days: 15)),
      'pestAlert': false,
      'diseaseAlert': false,
      'yield': 4.2,
      'yieldUnit': 't/ha',
      'notes': 'Wheat field in good condition, ready for next irrigation cycle',
      'createdAt': DateTime.now().subtract(const Duration(days: 60)),
      'updatedAt': DateTime.now(),
      'sensorData': {
        'soilMoisture': 75.2,
        'temperature': 28.5,
        'humidity': 65.0,
        'ph': 6.8,
        'nitrogen': 45.2,
        'phosphorus': 38.7,
        'potassium': 42.1,
        'lightIntensity': 850.0,
        'windSpeed': 12.3,
        'rainfall': 0.0,
      }
    },
    {
      'id': '2',
      'name': 'Field B - South Section',
      'location': 'South Farm',
      'area': 18.3,
      'areaUnit': 'ha',
      'cropType': 'Rice',
      'cropVariety': 'Pusa Basmati 1121',
      'status': 'Active',
      'plantedDate': DateTime.now().subtract(const Duration(days: 30)),
      'expectedHarvest': DateTime.now().add(const Duration(days: 110)),
      'soilType': 'Clay Loam',
      'soilPh': 7.2,
      'soilMoisture': 68.9,
      'temperature': 32.1,
      'humidity': 78.0,
      'irrigationType': 'Flood',
      'lastIrrigation': DateTime.now().subtract(const Duration(days: 1)),
      'fertilizerApplied': 'Urea',
      'lastFertilizer': DateTime.now().subtract(const Duration(days: 20)),
      'pestAlert': true,
      'diseaseAlert': false,
      'yield': 6.8,
      'yieldUnit': 't/ha',
      'notes': 'Rice field ready for irrigation, pest control needed',
      'createdAt': DateTime.now().subtract(const Duration(days: 45)),
      'updatedAt': DateTime.now(),
      'sensorData': {
        'soilMoisture': 68.9,
        'temperature': 32.1,
        'humidity': 78.0,
        'ph': 7.2,
        'nitrogen': 52.8,
        'phosphorus': 41.3,
        'potassium': 39.6,
        'lightIntensity': 920.0,
        'windSpeed': 8.7,
        'rainfall': 0.0,
      }
    },
    {
      'id': '3',
      'name': 'Field C - East Section',
      'location': 'East Farm',
      'area': 32.1,
      'areaUnit': 'ha',
      'cropType': 'Cotton',
      'cropVariety': 'Bollgard II',
      'status': 'Maintenance',
      'plantedDate': DateTime.now().subtract(const Duration(days: 60)),
      'expectedHarvest': DateTime.now().add(const Duration(days: 90)),
      'soilType': 'Sandy Loam',
      'soilPh': 6.5,
      'soilMoisture': 45.6,
      'temperature': 35.8,
      'humidity': 45.0,
      'irrigationType': 'Sprinkler',
      'lastIrrigation': DateTime.now().subtract(const Duration(days: 5)),
      'fertilizerApplied': 'DAP',
      'lastFertilizer': DateTime.now().subtract(const Duration(days: 25)),
      'pestAlert': false,
      'diseaseAlert': true,
      'yield': 2.8,
      'yieldUnit': 't/ha',
      'notes': 'Cotton field needs irrigation and disease treatment',
      'createdAt': DateTime.now().subtract(const Duration(days: 75)),
      'updatedAt': DateTime.now(),
      'sensorData': {
        'soilMoisture': 45.6,
        'temperature': 35.8,
        'humidity': 45.0,
        'ph': 6.5,
        'nitrogen': 38.9,
        'phosphorus': 35.2,
        'potassium': 41.7,
        'lightIntensity': 1100.0,
        'windSpeed': 15.6,
        'rainfall': 0.0,
      }
    },
  ];

  // Initialize real-time data generation
  void initialize() {
    _startRealTimeUpdates();
    _saveInitialData();
  }

  // Start real-time data updates
  void _startRealTimeUpdates() {
    _dataUpdateTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _updateFieldData();
    });
  }

  // Update field data with realistic variations
  void _updateFieldData() {
    for (int i = 0; i < _fields.length; i++) {
      final field = _fields[i];
      final sensorData = Map<String, dynamic>.from(field['sensorData']);

      // Simulate realistic sensor data changes
      sensorData['soilMoisture'] = _simulateSoilMoisture(sensorData['soilMoisture']);
      sensorData['temperature'] = _simulateTemperature(sensorData['temperature']);
      sensorData['humidity'] = _simulateHumidity(sensorData['humidity']);
      sensorData['ph'] = _simulatePH(sensorData['ph']);
      sensorData['nitrogen'] = _simulateNutrient(sensorData['nitrogen']);
      sensorData['phosphorus'] = _simulateNutrient(sensorData['phosphorus']);
      sensorData['potassium'] = _simulateNutrient(sensorData['potassium']);
      sensorData['lightIntensity'] = _simulateLightIntensity(sensorData['lightIntensity']);
      sensorData['windSpeed'] = _simulateWindSpeed(sensorData['windSpeed']);
      sensorData['rainfall'] = _simulateRainfall();

      // Update field data
      _fields[i]['sensorData'] = sensorData;
      _fields[i]['soilMoisture'] = sensorData['soilMoisture'];
      _fields[i]['temperature'] = sensorData['temperature'];
      _fields[i]['humidity'] = sensorData['humidity'];
      _fields[i]['soilPh'] = sensorData['ph'];
      _fields[i]['updatedAt'] = DateTime.now();

      // Check for alerts
      _checkAlerts(_fields[i]);

      // Update Firestore
      _updateFieldInFirestore(_fields[i]);
    }

    // Broadcast updated data
    _allFieldsController.add(_fields);
  }

  // Simulate realistic sensor data
  double _simulateSoilMoisture(double current) {
    double change = (_random.nextDouble() - 0.5) * 2.0; // ±1% change
    return (current + change).clamp(30.0, 95.0);
  }

  double _simulateTemperature(double current) {
    double change = (_random.nextDouble() - 0.5) * 1.5; // ±0.75°C change
    return (current + change).clamp(15.0, 45.0);
  }

  double _simulateHumidity(double current) {
    double change = (_random.nextDouble() - 0.5) * 3.0; // ±1.5% change
    return (current + change).clamp(30.0, 95.0);
  }

  double _simulatePH(double current) {
    double change = (_random.nextDouble() - 0.5) * 0.2; // ±0.1 change
    return (current + change).clamp(5.5, 8.5);
  }

  double _simulateNutrient(double current) {
    double change = (_random.nextDouble() - 0.5) * 2.0; // ±1 ppm change
    return (current + change).clamp(20.0, 80.0);
  }

  double _simulateLightIntensity(double current) {
    double change = (_random.nextDouble() - 0.5) * 50.0; // ±25 lux change
    return (current + change).clamp(200.0, 1200.0);
  }

  double _simulateWindSpeed(double current) {
    double change = (_random.nextDouble() - 0.5) * 3.0; // ±1.5 m/s change
    return (current + change).clamp(0.0, 25.0);
  }

  double _simulateRainfall() {
    // 10% chance of rainfall
    if (_random.nextDouble() < 0.1) {
      return _random.nextDouble() * 5.0; // 0-5mm rainfall
    }
    return 0.0;
  }

  // Check for alerts based on sensor data
  void _checkAlerts(Map<String, dynamic> field) {
    final sensorData = field['sensorData'];
    bool pestAlert = false;
    bool diseaseAlert = false;

    // Pest alert conditions
    if (sensorData['temperature'] > 35.0 && sensorData['humidity'] > 70.0) {
      pestAlert = _random.nextDouble() < 0.3; // 30% chance
    }

    // Disease alert conditions
    if (sensorData['soilMoisture'] > 85.0 && sensorData['humidity'] > 80.0) {
      diseaseAlert = _random.nextDouble() < 0.4; // 40% chance
    }

    field['pestAlert'] = pestAlert;
    field['diseaseAlert'] = diseaseAlert;

    // Update status based on conditions
    if (sensorData['soilMoisture'] < 50.0) {
      field['status'] = 'Needs Irrigation';
    } else if (pestAlert || diseaseAlert) {
      field['status'] = 'Alert';
    } else {
      field['status'] = 'Active';
    }
  }

  // Get real-time stream of all fields
  Stream<List<Map<String, dynamic>>> getAllFieldsStream() {
    return _allFieldsController.stream;
  }

  // Get real-time stream for specific field
  Stream<Map<String, dynamic>> getFieldStream(String fieldId) {
    if (!_fieldControllers.containsKey(fieldId)) {
      _fieldControllers[fieldId] = StreamController<Map<String, dynamic>>.broadcast();
    }
    return _fieldControllers[fieldId]!.stream;
  }

  // Get current field data
  List<Map<String, dynamic>> getCurrentFields() {
    return List.from(_fields);
  }

  // Update field in Firestore
  Future<void> _updateFieldInFirestore(Map<String, dynamic> field) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId != null) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('fields')
            .doc(field['id'])
            .set(field, SetOptions(merge: true));
      }
    } catch (e) {
      print('Error updating field in Firestore: $e');
    }
  }

  // Save initial data to Firestore
  Future<void> _saveInitialData() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId != null) {
        for (final field in _fields) {
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('fields')
              .doc(field['id'])
              .set(field, SetOptions(merge: true));
        }
      }
    } catch (e) {
      print('Error saving initial field data: $e');
    }
  }

  // Load fields from Firestore
  Future<void> loadFieldsFromFirestore() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId != null) {
        final snapshot = await _firestore
            .collection('users')
            .doc(userId)
            .collection('fields')
            .get();

        if (snapshot.docs.isNotEmpty) {
          _fields = snapshot.docs
              .map((doc) => doc.data())
              .toList();
          _allFieldsController.add(_fields);
        }
      }
    } catch (e) {
      print('Error loading fields from Firestore: $e');
    }
  }

  // Add new field
  Future<void> addField(Map<String, dynamic> fieldData) async {
    final newField = {
      ...fieldData,
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'createdAt': DateTime.now(),
      'updatedAt': DateTime.now(),
      'sensorData': _generateInitialSensorData(),
    };

    _fields.add(newField);
    await _updateFieldInFirestore(newField);
    _allFieldsController.add(_fields);
  }

  // Generate initial sensor data for new field
  Map<String, dynamic> _generateInitialSensorData() {
    return {
      'soilMoisture': 60.0 + _random.nextDouble() * 20.0,
      'temperature': 25.0 + _random.nextDouble() * 10.0,
      'humidity': 50.0 + _random.nextDouble() * 30.0,
      'ph': 6.0 + _random.nextDouble() * 2.0,
      'nitrogen': 40.0 + _random.nextDouble() * 20.0,
      'phosphorus': 35.0 + _random.nextDouble() * 20.0,
      'potassium': 40.0 + _random.nextDouble() * 20.0,
      'lightIntensity': 500.0 + _random.nextDouble() * 500.0,
      'windSpeed': 5.0 + _random.nextDouble() * 15.0,
      'rainfall': 0.0,
    };
  }

  // Dispose resources
  void dispose() {
    _dataUpdateTimer?.cancel();
    _allFieldsController.close();
    for (final controller in _fieldControllers.values) {
      controller.close();
    }
    _fieldControllers.clear();
  }
} 
 
 