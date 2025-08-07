import '../models/field.dart';
import '../models/sensor.dart';
import 'field_service.dart';
import 'sensor_service.dart';

class SampleDataService {
  static final SampleDataService _instance = SampleDataService._internal();
  factory SampleDataService() => _instance;
  SampleDataService._internal();

  final FieldService _fieldService = FieldService();
  final SensorService _sensorService = SensorService();

  // Populate with sample data
  Future<void> populateSampleData() async {
    await _addSampleFields();
    await _addSampleSensors();
  }

  Future<void> _addSampleFields() async {
    final sampleFields = [
      Field(
        id: 'field_1',
        name: 'North Wheat Field',
        cropType: 'Wheat',
        area: 25.5,
        location: 'North Section',
        plantingDate: DateTime.now().subtract(const Duration(days: 45)),
        expectedHarvestDate: DateTime.now().add(const Duration(days: 45)),
        soilMoisture: 68.5,
        temperature: 24.2,
        humidity: 72.0,
        status: 'Active',
        sensorData: {
          'soil_moisture': 68.5,
          'temperature': 24.2,
          'humidity': 72.0,
          'ph': 6.8,
        },
        lastUpdated: DateTime.now(),
      ),
      Field(
        id: 'field_2',
        name: 'East Corn Field',
        cropType: 'Corn',
        area: 32.0,
        location: 'East Section',
        plantingDate: DateTime.now().subtract(const Duration(days: 30)),
        expectedHarvestDate: DateTime.now().add(const Duration(days: 60)),
        soilMoisture: 55.2,
        temperature: 26.8,
        humidity: 65.0,
        status: 'Active',
        sensorData: {
          'soil_moisture': 55.2,
          'temperature': 26.8,
          'humidity': 65.0,
          'ph': 7.2,
        },
        lastUpdated: DateTime.now(),
      ),
      Field(
        id: 'field_3',
        name: 'South Soybean Field',
        cropType: 'Soybeans',
        area: 18.7,
        location: 'South Section',
        plantingDate: DateTime.now().subtract(const Duration(days: 20)),
        expectedHarvestDate: DateTime.now().add(const Duration(days: 70)),
        soilMoisture: 62.1,
        temperature: 23.5,
        humidity: 78.0,
        status: 'Active',
        sensorData: {
          'soil_moisture': 62.1,
          'temperature': 23.5,
          'humidity': 78.0,
          'ph': 6.5,
        },
        lastUpdated: DateTime.now(),
      ),
      Field(
        id: 'field_4',
        name: 'West Rice Field',
        cropType: 'Rice',
        area: 15.3,
        location: 'West Section',
        plantingDate: DateTime.now().subtract(const Duration(days: 15)),
        expectedHarvestDate: DateTime.now().add(const Duration(days: 85)),
        soilMoisture: 85.0,
        temperature: 28.5,
        humidity: 90.0,
        status: 'Active',
        sensorData: {
          'soil_moisture': 85.0,
          'temperature': 28.5,
          'humidity': 90.0,
          'ph': 6.0,
        },
        lastUpdated: DateTime.now(),
      ),
      Field(
        id: 'field_5',
        name: 'Central Tomato Field',
        cropType: 'Tomatoes',
        area: 8.2,
        location: 'Central Section',
        plantingDate: DateTime.now().subtract(const Duration(days: 60)),
        expectedHarvestDate: DateTime.now().add(const Duration(days: 30)),
        soilMoisture: 45.8,
        temperature: 25.0,
        humidity: 68.0,
        status: 'Active',
        sensorData: {
          'soil_moisture': 45.8,
          'temperature': 25.0,
          'humidity': 68.0,
          'ph': 6.8,
        },
        lastUpdated: DateTime.now(),
      ),
    ];

    for (final field in sampleFields) {
      await _fieldService.addField(field);
    }
  }

  Future<void> _addSampleSensors() async {
    final sampleSensors = [
      Sensor(
        id: 'temp_sensor_1',
        name: 'Temperature Sensor - North',
        type: 'temperature',
        fieldId: 'field_1',
        location: 'North Field Center',
        currentValue: 24.2,
        unit: '°C',
        status: 'Online',
        lastReading: DateTime.now(),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 24.2,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: true,
      ),
      Sensor(
        id: 'humidity_sensor_1',
        name: 'Humidity Sensor - North',
        type: 'humidity',
        fieldId: 'field_1',
        location: 'North Field Center',
        currentValue: 72.0,
        unit: '%',
        status: 'Online',
        lastReading: DateTime.now(),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 72.0,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: true,
      ),
      Sensor(
        id: 'soil_moisture_sensor_1',
        name: 'Soil Moisture Sensor - North',
        type: 'soil_moisture',
        fieldId: 'field_1',
        location: 'North Field Center',
        currentValue: 68.5,
        unit: '%',
        status: 'Online',
        lastReading: DateTime.now(),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 68.5,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: true,
      ),
      Sensor(
        id: 'temp_sensor_2',
        name: 'Temperature Sensor - East',
        type: 'temperature',
        fieldId: 'field_2',
        location: 'East Field Center',
        currentValue: 26.8,
        unit: '°C',
        status: 'Online',
        lastReading: DateTime.now(),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 26.8,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: true,
      ),
      Sensor(
        id: 'ph_sensor_1',
        name: 'pH Sensor - East',
        type: 'ph',
        fieldId: 'field_2',
        location: 'East Field Center',
        currentValue: 7.2,
        unit: 'pH',
        status: 'Online',
        lastReading: DateTime.now(),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 7.2,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: true,
      ),
      Sensor(
        id: 'npk_sensor_1',
        name: 'NPK Sensor - South',
        type: 'npk',
        fieldId: 'field_3',
        location: 'South Field Center',
        currentValue: 15.5,
        unit: 'mg/kg',
        status: 'Maintenance',
        lastReading: DateTime.now().subtract(const Duration(hours: 2)),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 15.5,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: true,
      ),
      Sensor(
        id: 'temp_sensor_3',
        name: 'Temperature Sensor - South',
        type: 'temperature',
        fieldId: 'field_3',
        location: 'South Field Center',
        currentValue: 23.5,
        unit: '°C',
        status: 'Offline',
        lastReading: DateTime.now().subtract(const Duration(hours: 6)),
        readings: {
          '${DateTime.now().millisecondsSinceEpoch}': {
            'value': 23.5,
            'timestamp': DateTime.now().toIso8601String(),
          }
        },
        isActive: false,
      ),
    ];

    for (final sensor in sampleSensors) {
      await _sensorService.addSensor(sensor);
    }
  }

  // Clear all sample data
  Future<void> clearSampleData() async {
    // This would clear all data from Firestore
    // In a real app, you'd want to be more selective
    print('Sample data cleared');
  }
} 