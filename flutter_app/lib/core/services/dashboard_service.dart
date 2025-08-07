import '../models/field_model.dart';
import '../models/sensor_model.dart';
import '../models/activity_model.dart';

class DashboardService {
  // Mock data - in real app, this would come from API/database
  static final List<FieldModel> _fields = [
    FieldModel(
      id: '1',
      name: 'Field A - North Section',
      location: 'North Farm',
      area: 25.5,
      cropType: CropType.rice,
      status: FieldStatus.active,
      plantedDate: DateTime.now().subtract(const Duration(days: 45)),
      soilMoisture: 75.2,
      soilPh: 6.8,
      temperature: 28.5,
      notes: 'Rice field in good condition',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      updatedAt: DateTime.now(),
    ),
    FieldModel(
      id: '2',
      name: 'Field B - South Section',
      location: 'South Farm',
      area: 18.3,
      cropType: CropType.wheat,
      status: FieldStatus.active,
      plantedDate: DateTime.now().subtract(const Duration(days: 30)),
      soilMoisture: 68.9,
      soilPh: 7.2,
      temperature: 26.8,
      notes: 'Wheat field ready for irrigation',
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      updatedAt: DateTime.now(),
    ),
    FieldModel(
      id: '3',
      name: 'Field C - East Section',
      location: 'East Farm',
      area: 32.1,
      cropType: CropType.cotton,
      status: FieldStatus.maintenance,
      plantedDate: DateTime.now().subtract(const Duration(days: 60)),
      soilMoisture: 45.6,
      soilPh: 6.5,
      temperature: 31.2,
      notes: 'Cotton field needs attention',
      createdAt: DateTime.now().subtract(const Duration(days: 75)),
      updatedAt: DateTime.now(),
    ),
  ];

  static final List<SensorModel> _sensors = [
    SensorModel(
      id: '1',
      name: 'Moisture Sensor A1',
      fieldId: '1',
      type: SensorType.moisture,
      status: SensorStatus.active,
      currentValue: 75.2,
      unit: '%',
      minThreshold: 60.0,
      maxThreshold: 85.0,
      lastReading: DateTime.now(),
      lastMaintenance: DateTime.now().subtract(const Duration(days: 15)),
      location: 'North-East corner',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      updatedAt: DateTime.now(),
    ),
    SensorModel(
      id: '2',
      name: 'Temperature Sensor B1',
      fieldId: '2',
      type: SensorType.temperature,
      status: SensorStatus.active,
      currentValue: 26.8,
      unit: '°C',
      minThreshold: 20.0,
      maxThreshold: 35.0,
      lastReading: DateTime.now(),
      lastMaintenance: DateTime.now().subtract(const Duration(days: 10)),
      location: 'Center',
      createdAt: DateTime.now().subtract(const Duration(days: 45)),
      updatedAt: DateTime.now(),
    ),
    SensorModel(
      id: '3',
      name: 'pH Sensor C1',
      fieldId: '3',
      type: SensorType.ph,
      status: SensorStatus.error,
      currentValue: 6.5,
      unit: 'pH',
      minThreshold: 6.0,
      maxThreshold: 7.5,
      lastReading: DateTime.now().subtract(const Duration(hours: 2)),
      lastMaintenance: DateTime.now().subtract(const Duration(days: 5)),
      location: 'South-West corner',
      createdAt: DateTime.now().subtract(const Duration(days: 75)),
      updatedAt: DateTime.now(),
    ),
  ];

  static final List<ActivityModel> _activities = [
    ActivityModel(
      id: '1',
      title: 'Irrigation System Activated',
      description: 'Field A - North Section irrigation started',
      type: ActivityType.irrigation,
      priority: ActivityPriority.medium,
      fieldId: '1',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    ActivityModel(
      id: '2',
      title: 'Sensor Alert: Low Moisture',
      description: 'Field C - East Section moisture below threshold',
      type: ActivityType.sensor_alert,
      priority: ActivityPriority.high,
      fieldId: '3',
      sensorId: '3',
      timestamp: DateTime.now().subtract(const Duration(hours: 4)),
      createdAt: DateTime.now().subtract(const Duration(hours: 4)),
    ),
    ActivityModel(
      id: '3',
      title: 'Weather Alert: Heavy Rain Expected',
      description: 'Heavy rainfall expected in next 24 hours',
      type: ActivityType.weather_alert,
      priority: ActivityPriority.high,
      timestamp: DateTime.now().subtract(const Duration(hours: 6)),
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
    ),
  ];

  // Dashboard Statistics
  static Map<String, dynamic> getDashboardStats() {
    final activeFields = _fields.where((field) => field.status == FieldStatus.active).length;
    final activeSensors = _sensors.where((sensor) => sensor.status == SensorStatus.active).length;
    final overallHealth = _calculateOverallHealth();
    final waterUsage = _calculateWaterUsage();

    return {
      'activeFields': activeFields,
      'activeSensors': activeSensors,
      'overallHealth': overallHealth,
      'waterUsage': waterUsage,
      'totalFields': _fields.length,
      'totalSensors': _sensors.length,
      'alerts': _activities.where((activity) => activity.priority == ActivityPriority.high || activity.priority == ActivityPriority.critical).length,
    };
  }

  static double _calculateOverallHealth() {
    if (_fields.isEmpty) return 0.0;
    
    double totalHealth = 0.0;
    int validFields = 0;

    for (final field in _fields) {
      if (field.status == FieldStatus.active) {
        // Calculate health based on soil conditions
        double moistureHealth = _calculateMoistureHealth(field.soilMoisture);
        double phHealth = _calculatePhHealth(field.soilPh);
        double tempHealth = _calculateTemperatureHealth(field.temperature);
        
        totalHealth += (moistureHealth + phHealth + tempHealth) / 3;
        validFields++;
      }
    }

    return validFields > 0 ? (totalHealth / validFields) * 100 : 0.0;
  }

  static double _calculateMoistureHealth(double moisture) {
    if (moisture >= 60 && moisture <= 85) return 1.0;
    if (moisture >= 50 && moisture <= 90) return 0.8;
    if (moisture >= 40 && moisture <= 95) return 0.6;
    return 0.3;
  }

  static double _calculatePhHealth(double ph) {
    if (ph >= 6.0 && ph <= 7.5) return 1.0;
    if (ph >= 5.5 && ph <= 8.0) return 0.8;
    if (ph >= 5.0 && ph <= 8.5) return 0.6;
    return 0.3;
  }

  static double _calculateTemperatureHealth(double temp) {
    if (temp >= 20 && temp <= 35) return 1.0;
    if (temp >= 15 && temp <= 40) return 0.8;
    if (temp >= 10 && temp <= 45) return 0.6;
    return 0.3;
  }

  static double _calculateWaterUsage() {
    // Mock calculation - in real app, this would come from irrigation logs
    return 1250.0; // liters
  }

  // Get recent activities
  static List<ActivityModel> getRecentActivities({int limit = 5}) {
    final sortedActivities = List<ActivityModel>.from(_activities)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    return sortedActivities.take(limit).toList();
  }

  // Get fields
  static List<FieldModel> getFields() {
    return List<FieldModel>.from(_fields);
  }

  // Get sensors
  static List<SensorModel> getSensors() {
    return List<SensorModel>.from(_sensors);
  }

  // Get sensors by field
  static List<SensorModel> getSensorsByField(String fieldId) {
    return _sensors.where((sensor) => sensor.fieldId == fieldId).toList();
  }

  // Get field by ID
  static FieldModel? getFieldById(String fieldId) {
    try {
      return _fields.firstWhere((field) => field.id == fieldId);
    } catch (e) {
      return null;
    }
  }

  // Get sensor by ID
  static SensorModel? getSensorById(String sensorId) {
    try {
      return _sensors.firstWhere((sensor) => sensor.id == sensorId);
    } catch (e) {
      return null;
    }
  }

  // Add new field
  static void addField(FieldModel field) {
    _fields.add(field);
  }

  // Add new sensor
  static void addSensor(SensorModel sensor) {
    _sensors.add(sensor);
  }

  // Add new activity
  static void addActivity(ActivityModel activity) {
    _activities.add(activity);
  }

  // Update field
  static void updateField(FieldModel updatedField) {
    final index = _fields.indexWhere((field) => field.id == updatedField.id);
    if (index != -1) {
      _fields[index] = updatedField;
    }
  }

  // Update sensor
  static void updateSensor(SensorModel updatedSensor) {
    final index = _sensors.indexWhere((sensor) => sensor.id == updatedSensor.id);
    if (index != -1) {
      _sensors[index] = updatedSensor;
    }
  }
} 