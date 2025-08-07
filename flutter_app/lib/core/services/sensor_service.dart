import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sensor.dart';

class SensorService {
  static final SensorService _instance = SensorService._internal();
  factory SensorService() => _instance;
  SensorService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get real-time stream of all sensors
  Stream<List<Sensor>> getSensorsStream() {
    return _firestore
        .collection('sensors')
        .orderBy('lastReading', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Sensor.fromMap(data);
      }).toList();
    });
  }

  // Get all sensors synchronously
  Future<List<Sensor>> getSensors() async {
    try {
      final snapshot = await _firestore
          .collection('sensors')
          .orderBy('lastReading', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Sensor.fromMap(data);
      }).toList();
    } catch (e) {
      print('Error getting sensors: $e');
      return [];
    }
  }

  // Get sensors by field
  Stream<List<Sensor>> getSensorsByField(String fieldId) {
    return _firestore
        .collection('sensors')
        .where('fieldId', isEqualTo: fieldId)
        .orderBy('lastReading', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Sensor.fromMap(data);
      }).toList();
    });
  }

  // Get sensors by type
  Stream<List<Sensor>> getSensorsByType(String type) {
    return _firestore
        .collection('sensors')
        .where('type', isEqualTo: type)
        .orderBy('lastReading', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Sensor.fromMap(data);
      }).toList();
    });
  }

  // Get online sensors
  Stream<List<Sensor>> getOnlineSensors() {
    return _firestore
        .collection('sensors')
        .where('status', isEqualTo: 'Online')
        .orderBy('lastReading', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Sensor.fromMap(data);
      }).toList();
    });
  }

  // Add a new sensor
  Future<bool> addSensor(Sensor sensor) async {
    try {
      await _firestore.collection('sensors').doc(sensor.id).set(sensor.toMap());
      return true;
    } catch (e) {
      print('Error adding sensor: $e');
      return false;
    }
  }

  // Update sensor reading
  Future<bool> updateSensorReading(String sensorId, double value) async {
    try {
      final now = DateTime.now();
      await _firestore.collection('sensors').doc(sensorId).update({
        'currentValue': value,
        'lastReading': now.toIso8601String(),
        'readings': {
          now.millisecondsSinceEpoch.toString(): {
            'value': value,
            'timestamp': now.toIso8601String(),
          }
        }
      });
      return true;
    } catch (e) {
      print('Error updating sensor reading: $e');
      return false;
    }
  }

  // Update sensor status
  Future<bool> updateSensorStatus(String sensorId, String status) async {
    try {
      await _firestore.collection('sensors').doc(sensorId).update({
        'status': status,
        'lastReading': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error updating sensor status: $e');
      return false;
    }
  }

  // Delete a sensor
  Future<bool> deleteSensor(String sensorId) async {
    try {
      await _firestore.collection('sensors').doc(sensorId).delete();
      return true;
    } catch (e) {
      print('Error deleting sensor: $e');
      return false;
    }
  }

  // Get sensor statistics
  Future<Map<String, dynamic>> getSensorStats() async {
    try {
      final sensorsSnapshot = await _firestore.collection('sensors').get();
      final sensors = sensorsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Sensor.fromMap(data);
      }).toList();

      final onlineSensors = sensors.where((sensor) => sensor.status == 'Online').length;
      final totalSensors = sensors.length;
      final offlineSensors = sensors.where((sensor) => sensor.status == 'Offline').length;
      final maintenanceSensors = sensors.where((sensor) => sensor.status == 'Maintenance').length;

      // Group sensors by type
      final sensorsByType = <String, int>{};
      for (final sensor in sensors) {
        sensorsByType[sensor.type] = (sensorsByType[sensor.type] ?? 0) + 1;
      }

      return {
        'totalSensors': totalSensors,
        'onlineSensors': onlineSensors,
        'offlineSensors': offlineSensors,
        'maintenanceSensors': maintenanceSensors,
        'sensorsByType': sensorsByType,
      };
    } catch (e) {
      print('Error getting sensor stats: $e');
      return {
        'totalSensors': 0,
        'onlineSensors': 0,
        'offlineSensors': 0,
        'maintenanceSensors': 0,
        'sensorsByType': {},
      };
    }
  }

  // Simulate real-time sensor data updates
  void startSensorSimulation() {
    // This would be replaced with actual IoT sensor data in production
    // For demo purposes, we'll simulate sensor readings
    Future.delayed(const Duration(seconds: 30), () {
      _simulateSensorReadings();
    });
  }

  void _simulateSensorReadings() {
    // Simulate temperature sensor readings
    _simulateTemperatureSensor();
    // Simulate humidity sensor readings
    _simulateHumiditySensor();
    // Simulate soil moisture sensor readings
    _simulateSoilMoistureSensor();
  }

  void _simulateTemperatureSensor() {
    // Simulate temperature variations
    final baseTemp = 25.0;
    final variation = (DateTime.now().millisecond % 10) - 5;
    final newTemp = baseTemp + variation;
    
    // Update a sample temperature sensor
    updateSensorReading('temp_sensor_1', newTemp);
  }

  void _simulateHumiditySensor() {
    // Simulate humidity variations
    final baseHumidity = 65.0;
    final variation = (DateTime.now().millisecond % 15) - 7;
    final newHumidity = baseHumidity + variation;
    
    // Update a sample humidity sensor
    updateSensorReading('humidity_sensor_1', newHumidity);
  }

  void _simulateSoilMoistureSensor() {
    // Simulate soil moisture variations
    final baseMoisture = 45.0;
    final variation = (DateTime.now().millisecond % 20) - 10;
    final newMoisture = baseMoisture + variation;
    
    // Update a sample soil moisture sensor
    updateSensorReading('soil_moisture_sensor_1', newMoisture);
  }
}
