import 'package:flutter/foundation.dart';
import '../models/field.dart';
import '../models/sensor.dart';
import '../models/weather.dart';
import '../services/field_service.dart';
import '../services/sensor_service.dart';
import '../services/weather_service.dart';

class DashboardProvider extends ChangeNotifier {
  final FieldService _fieldService = FieldService();
  final SensorService _sensorService = SensorService();
  final WeatherService _weatherService = WeatherService();

  List<Field> _fields = [];
  List<Sensor> _sensors = [];
  Weather? _weather;
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _error;

  // Getters
  List<Field> get fields => _fields;
  List<Sensor> get sensors => _sensors;
  Weather? get weather => _weather;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize dashboard with real-time data
  void initializeDashboard() {
    _isLoading = true;
    notifyListeners();

    // Start real-time streams
    _startFieldStream();
    _startSensorStream();
    _startWeatherStream();
    _loadDashboardStats();

    // Start simulations for demo
    _weatherService.startWeatherSimulation();
    _sensorService.startSensorSimulation();
  }

  void _startFieldStream() {
    _fieldService.getFieldsStream().listen(
      (fields) {
        _fields = fields;
        _updateStats();
        notifyListeners();
      },
      onError: (error) {
        _error = 'Error loading fields: $error';
        notifyListeners();
      },
    );
  }

  void _startSensorStream() {
    _sensorService.getSensorsStream().listen(
      (sensors) {
        _sensors = sensors;
        _updateStats();
        notifyListeners();
      },
      onError: (error) {
        _error = 'Error loading sensors: $error';
        notifyListeners();
      },
    );
  }

  void _startWeatherStream() {
    _weatherService.getWeatherStream().listen(
      (weather) {
        _weather = weather;
        notifyListeners();
      },
      onError: (error) {
        _error = 'Error loading weather: $error';
        notifyListeners();
      },
    );
  }

  Future<void> _loadDashboardStats() async {
    try {
      final fieldStats = await _fieldService.getDashboardStats();
      final sensorStats = await _sensorService.getSensorStats();
      
      _stats = {
        ...fieldStats,
        ...sensorStats,
      };
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error loading dashboard stats: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void _updateStats() {
    // Update stats based on current data
    final activeFields = _fields.where((field) => field.status == 'Active').length;
    final totalFields = _fields.length;
    final totalArea = _fields.fold(0.0, (sum, field) => sum + field.area);
    
    final onlineSensors = _sensors.where((sensor) => sensor.status == 'Online').length;
    final totalSensors = _sensors.length;

    _stats = {
      ..._stats,
      'activeFields': activeFields,
      'totalFields': totalFields,
      'totalArea': totalArea,
      'onlineSensors': onlineSensors,
      'totalSensors': totalSensors,
    };
  }

  // Get fields by status
  List<Field> getFieldsByStatus(String status) {
    return _fields.where((field) => field.status == status).toList();
  }

  // Get sensors by type
  List<Sensor> getSensorsByType(String type) {
    return _sensors.where((sensor) => sensor.type == type).toList();
  }

  // Get online sensors
  List<Sensor> getOnlineSensors() {
    return _sensors.where((sensor) => sensor.status == 'Online').toList();
  }

  // Get offline sensors
  List<Sensor> getOfflineSensors() {
    return _sensors.where((sensor) => sensor.status == 'Offline').toList();
  }

  // Get weather recommendations
  Future<List<String>> getWeatherRecommendations() async {
    if (_weather == null) return [];
    return await _weatherService.getFarmingRecommendations(_weather!);
  }

  // Get weather alerts
  Future<List<Map<String, dynamic>>> getWeatherAlerts() async {
    return await _weatherService.getWeatherAlerts();
  }

  // Refresh dashboard data
  Future<void> refreshDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _loadDashboardStats();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Error refreshing dashboard: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Dispose
  @override
  void dispose() {
    super.dispose();
  }
}
