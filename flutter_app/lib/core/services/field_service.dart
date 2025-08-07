import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/field.dart';

class FieldService {
  static final FieldService _instance = FieldService._internal();
  factory FieldService() => _instance;
  FieldService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get real-time stream of all fields
  Stream<List<Field>> getFieldsStream() {
    return _firestore
        .collection('fields')
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Field.fromMap(data);
      }).toList();
    });
  }

  // Get a specific field
  Future<Field?> getField(String fieldId) async {
    try {
      final doc = await _firestore.collection('fields').doc(fieldId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return Field.fromMap(data);
      }
      return null;
    } catch (e) {
      print('Error getting field: $e');
      return null;
    }
  }

  // Add a new field
  Future<bool> addField(Field field) async {
    try {
      await _firestore.collection('fields').doc(field.id).set(field.toMap());
      return true;
    } catch (e) {
      print('Error adding field: $e');
      return false;
    }
  }

  // Update a field
  Future<bool> updateField(Field field) async {
    try {
      await _firestore.collection('fields').doc(field.id).update(field.toMap());
      return true;
    } catch (e) {
      print('Error updating field: $e');
      return false;
    }
  }

  // Delete a field
  Future<bool> deleteField(String fieldId) async {
    try {
      await _firestore.collection('fields').doc(fieldId).delete();
      return true;
    } catch (e) {
      print('Error deleting field: $e');
      return false;
    }
  }

  // Update sensor data for a field
  Future<bool> updateFieldSensorData(String fieldId, Map<String, dynamic> sensorData) async {
    try {
      await _firestore.collection('fields').doc(fieldId).update({
        'sensorData': sensorData,
        'lastUpdated': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Error updating field sensor data: $e');
      return false;
    }
  }

  // Get fields by status
  Stream<List<Field>> getFieldsByStatus(String status) {
    return _firestore
        .collection('fields')
        .where('status', isEqualTo: status)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Field.fromMap(data);
      }).toList();
    });
  }

  // Get fields by crop type
  Stream<List<Field>> getFieldsByCropType(String cropType) {
    return _firestore
        .collection('fields')
        .where('cropType', isEqualTo: cropType)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Field.fromMap(data);
      }).toList();
    });
  }

  // Get dashboard statistics
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final fieldsSnapshot = await _firestore.collection('fields').get();
      final fields = fieldsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return Field.fromMap(data);
      }).toList();

      final activeFields = fields.where((field) => field.status == 'Active').length;
      final totalFields = fields.length;
      final totalArea = fields.fold(0.0, (sum, field) => sum + field.area);

      // Calculate average soil moisture
      final avgSoilMoisture = fields.isNotEmpty
          ? fields.fold(0.0, (sum, field) => sum + field.soilMoisture) / fields.length
          : 0.0;

      // Calculate average temperature
      final avgTemperature = fields.isNotEmpty
          ? fields.fold(0.0, (sum, field) => sum + field.temperature) / fields.length
          : 0.0;

      return {
        'activeFields': activeFields,
        'totalFields': totalFields,
        'totalArea': totalArea,
        'avgSoilMoisture': avgSoilMoisture,
        'avgTemperature': avgTemperature,
      };
    } catch (e) {
      print('Error getting dashboard stats: $e');
      return {
        'activeFields': 0,
        'totalFields': 0,
        'totalArea': 0.0,
        'avgSoilMoisture': 0.0,
        'avgTemperature': 0.0,
      };
    }
  }
}
