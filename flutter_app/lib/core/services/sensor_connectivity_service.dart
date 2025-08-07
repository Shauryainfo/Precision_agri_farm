import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:http/http.dart' as http;
import '../models/sensor.dart';
import 'sensor_service.dart';

class SensorConnectivityService {
  static final SensorConnectivityService _instance = SensorConnectivityService._internal();
  factory SensorConnectivityService() => _instance;
  SensorConnectivityService._internal();

  final SensorService _sensorService = SensorService();
  final NetworkInfo _networkInfo = NetworkInfo();
  
  // Bluetooth devices
  Map<String, BluetoothDevice> _connectedBluetoothDevices = {};
  Map<String, StreamSubscription<List<ScanResult>>> _bluetoothScanSubscriptions = {};
  
  // WiFi sensors
  Map<String, Timer> _wifiSensorTimers = {};
  Map<String, String> _wifiSensorEndpoints = {};
  
  // Sensor data streams
  Map<String, StreamController<SensorData>> _sensorDataControllers = {};
  
  // Configuration
  static const Duration _scanDuration = Duration(seconds: 10);
  static const Duration _dataUpdateInterval = Duration(seconds: 30);
  
  // Sensor types and their characteristics
  static const Map<String, Map<String, dynamic>> _sensorTypes = {
    'soil_moisture': {
      'service_uuid': '1812', // Environmental Sensing Service
      'characteristic_uuid': '2A6E', // Temperature
      'unit': '%',
      'range': {'min': 0, 'max': 100},
    },
    'temperature': {
      'service_uuid': '1812',
      'characteristic_uuid': '2A6E',
      'unit': '°C',
      'range': {'min': -40, 'max': 80},
    },
    'humidity': {
      'service_uuid': '1812',
      'characteristic_uuid': '2A6F', // Humidity
      'unit': '%',
      'range': {'min': 0, 'max': 100},
    },
    'ph': {
      'service_uuid': '1812',
      'characteristic_uuid': '2A6E',
      'unit': 'pH',
      'range': {'min': 0, 'max': 14},
    },
    'nitrogen': {
      'service_uuid': '1812',
      'characteristic_uuid': '2A6E',
      'unit': 'ppm',
      'range': {'min': 0, 'max': 1000},
    },
  };

  // ==================== BLUETOOTH SENSORS ====================

  /// Scan for Bluetooth sensors
  Future<List<BluetoothDevice>> scanForBluetoothSensors() async {
    try {
      // Check if Bluetooth is available
      if (!await FlutterBluePlus.isSupported) {
        throw Exception('Bluetooth is not supported on this device');
      }

      // Check if Bluetooth is on
      if (await FlutterBluePlus.adapterState.first != BluetoothAdapterState.on) {
        throw Exception('Please turn on Bluetooth');
      }

      List<BluetoothDevice> foundSensors = [];
      
      // Start scanning
      await FlutterBluePlus.startScan(
        timeout: _scanDuration,
        androidUsesFineLocation: true,
      );

      // Listen for scan results
      await for (List<ScanResult> results in FlutterBluePlus.scanResults) {
        for (ScanResult result in results) {
          // Check if device is a sensor (look for specific names or services)
          if (_isSensorDevice(result.device)) {
            foundSensors.add(result.device);
          }
        }
      }

      return foundSensors;
    } catch (e) {
      print('Error scanning for Bluetooth sensors: $e');
      rethrow;
    }
  }

  /// Check if a Bluetooth device is a sensor
  bool _isSensorDevice(BluetoothDevice device) {
    // Check device name patterns
    final name = device.platformName.toLowerCase();
    final sensorKeywords = [
      'sensor', 'soil', 'moisture', 'temperature', 'humidity', 
      'ph', 'nitrogen', 'agriculture', 'farm', 'iot'
    ];
    
    return sensorKeywords.any((keyword) => name.contains(keyword));
  }

  /// Connect to a Bluetooth sensor
  Future<bool> connectToBluetoothSensor(BluetoothDevice device, String sensorId) async {
    try {
      // Connect to device
      await device.connect(timeout: Duration(seconds: 10));
      
      // Discover services
      List<BluetoothService> services = await device.discoverServices();
      
      // Find sensor service
      BluetoothService? sensorService = services.firstWhere(
        (service) => service.uuid.toString().toUpperCase().contains('1812'),
        orElse: () => throw Exception('Sensor service not found'),
      );

      // Find characteristic for reading data
      BluetoothCharacteristic? dataCharacteristic = sensorService.characteristics.firstWhere(
        (char) => char.properties.read,
        orElse: () => throw Exception('Data characteristic not found'),
      );

      // Subscribe to notifications
      await dataCharacteristic.setNotifyValue(true);
      
      // Listen for data updates
      dataCharacteristic.onValueReceived.listen((value) {
        _processBluetoothSensorData(sensorId, value);
      });

      // Store connected device
      _connectedBluetoothDevices[sensorId] = device;
      
      // Create data stream controller
      _sensorDataControllers[sensorId] = StreamController<SensorData>.broadcast();

      print('Successfully connected to Bluetooth sensor: ${device.platformName}');
      return true;
    } catch (e) {
      print('Error connecting to Bluetooth sensor: $e');
      return false;
    }
  }

  /// Process data from Bluetooth sensor
  void _processBluetoothSensorData(String sensorId, List<int> data) {
    try {
      // Convert bytes to sensor value (implementation depends on sensor protocol)
      double value = _convertBytesToSensorValue(data);
      
      // Create sensor data object
      SensorData sensorData = SensorData(
        sensorId: sensorId,
        value: value,
        timestamp: DateTime.now(),
        type: _getSensorTypeFromId(sensorId),
        unit: _getSensorUnit(sensorId),
      );

      // Update sensor service
      _sensorService.updateSensorReading(sensorId, value);
      
      // Broadcast to listeners
      _sensorDataControllers[sensorId]?.add(sensorData);
      
    } catch (e) {
      print('Error processing Bluetooth sensor data: $e');
    }
  }

  /// Convert Bluetooth data bytes to sensor value
  double _convertBytesToSensorValue(List<int> data) {
    // This is a generic implementation - adjust based on your sensor protocol
    if (data.length >= 2) {
      // Assume 16-bit value (most common for sensors)
      int rawValue = (data[0] << 8) | data[1];
      return rawValue / 100.0; // Scale factor
    }
    return 0.0;
  }

  /// Disconnect from Bluetooth sensor
  Future<void> disconnectBluetoothSensor(String sensorId) async {
    try {
      BluetoothDevice? device = _connectedBluetoothDevices[sensorId];
      if (device != null) {
        await device.disconnect();
        _connectedBluetoothDevices.remove(sensorId);
        _sensorDataControllers[sensorId]?.close();
        _sensorDataControllers.remove(sensorId);
        print('Disconnected from Bluetooth sensor: $sensorId');
      }
    } catch (e) {
      print('Error disconnecting from Bluetooth sensor: $e');
    }
  }

  // ==================== WIFI SENSORS ====================

  /// Scan for WiFi sensors on local network
  Future<List<Map<String, dynamic>>> scanForWifiSensors() async {
    try {
      List<Map<String, dynamic>> foundSensors = [];
      
      // Get local IP address
      String? wifiIP = await _networkInfo.getWifiIP();
      if (wifiIP == null) {
        throw Exception('Not connected to WiFi network');
      }

      // Get network prefix (e.g., 192.168.1)
      String networkPrefix = wifiIP.substring(0, wifiIP.lastIndexOf('.'));
      
      // Scan common ports for sensor endpoints
      List<int> commonPorts = [80, 8080, 3000, 5000, 8000];
      
      for (int i = 1; i <= 254; i++) {
        String ip = '$networkPrefix.$i';
        
        for (int port in commonPorts) {
          try {
            // Try to connect to potential sensor endpoint
            final response = await http.get(
              Uri.parse('http://$ip:$port/sensor/info'),
              headers: {'Accept': 'application/json'},
            ).timeout(Duration(milliseconds: 500));

            if (response.statusCode == 200) {
              final data = json.decode(response.body);
              if (_isWifiSensor(data)) {
                foundSensors.add({
                  'ip': ip,
                  'port': port,
                  'name': data['name'] ?? 'Unknown Sensor',
                  'type': data['type'] ?? 'unknown',
                  'id': data['id'] ?? 'wifi_${ip}_$port',
                });
              }
            }
          } catch (e) {
            // Continue scanning - this IP/port combination is not a sensor
            continue;
          }
        }
      }

      return foundSensors;
    } catch (e) {
      print('Error scanning for WiFi sensors: $e');
      rethrow;
    }
  }

  /// Check if a WiFi device is a sensor
  bool _isWifiSensor(Map<String, dynamic> data) {
    // Check for sensor-specific fields in the response
    return data.containsKey('sensor') || 
           data.containsKey('type') && data['type'].toString().toLowerCase().contains('sensor');
  }

  /// Connect to a WiFi sensor
  Future<bool> connectToWifiSensor(String ip, int port, String sensorId) async {
    try {
      String endpoint = 'http://$ip:$port';
      
      // Test connection
      final response = await http.get(
        Uri.parse('$endpoint/sensor/status'),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        // Store endpoint
        _wifiSensorEndpoints[sensorId] = endpoint;
        
        // Create data stream controller
        _sensorDataControllers[sensorId] = StreamController<SensorData>.broadcast();
        
        // Start periodic data polling
        _startWifiSensorPolling(sensorId);
        
        print('Successfully connected to WiFi sensor: $endpoint');
        return true;
      } else {
        throw Exception('Failed to connect to WiFi sensor');
      }
    } catch (e) {
      print('Error connecting to WiFi sensor: $e');
      return false;
    }
  }

  /// Start polling WiFi sensor for data
  void _startWifiSensorPolling(String sensorId) {
    Timer timer = Timer.periodic(_dataUpdateInterval, (timer) async {
      await _pollWifiSensorData(sensorId);
    });
    
    _wifiSensorTimers[sensorId] = timer;
  }

  /// Poll data from WiFi sensor
  Future<void> _pollWifiSensorData(String sensorId) async {
    try {
      String? endpoint = _wifiSensorEndpoints[sensorId];
      if (endpoint == null) return;

      final response = await http.get(
        Uri.parse('$endpoint/sensor/data'),
        headers: {'Accept': 'application/json'},
      ).timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _processWifiSensorData(sensorId, data);
      }
    } catch (e) {
      print('Error polling WiFi sensor data: $e');
    }
  }

  /// Process data from WiFi sensor
  void _processWifiSensorData(String sensorId, Map<String, dynamic> data) {
    try {
      double value = (data['value'] as num).toDouble();
      
      SensorData sensorData = SensorData(
        sensorId: sensorId,
        value: value,
        timestamp: DateTime.now(),
        type: data['type'] ?? _getSensorTypeFromId(sensorId),
        unit: data['unit'] ?? _getSensorUnit(sensorId),
      );

      // Update sensor service
      _sensorService.updateSensorReading(sensorId, value);
      
      // Broadcast to listeners
      _sensorDataControllers[sensorId]?.add(sensorData);
      
    } catch (e) {
      print('Error processing WiFi sensor data: $e');
    }
  }

  /// Disconnect from WiFi sensor
  Future<void> disconnectWifiSensor(String sensorId) async {
    try {
      Timer? timer = _wifiSensorTimers[sensorId];
      if (timer != null) {
        timer.cancel();
        _wifiSensorTimers.remove(sensorId);
      }
      
      _wifiSensorEndpoints.remove(sensorId);
      _sensorDataControllers[sensorId]?.close();
      _sensorDataControllers.remove(sensorId);
      
      print('Disconnected from WiFi sensor: $sensorId');
    } catch (e) {
      print('Error disconnecting from WiFi sensor: $e');
    }
  }

  // ==================== UNIFIED SENSOR INTERFACE ====================

  /// Get sensor data stream
  Stream<SensorData> getSensorDataStream(String sensorId) {
    return _sensorDataControllers[sensorId]?.stream ?? 
           Stream.empty();
  }

  /// Get all connected sensors
  Map<String, String> getConnectedSensors() {
    Map<String, String> connected = {};
    
    // Add Bluetooth sensors
    _connectedBluetoothDevices.forEach((sensorId, device) {
      connected[sensorId] = 'Bluetooth: ${device.platformName}';
    });
    
    // Add WiFi sensors
    _wifiSensorEndpoints.forEach((sensorId, endpoint) {
      connected[sensorId] = 'WiFi: $endpoint';
    });
    
    return connected;
  }

  /// Disconnect from all sensors
  Future<void> disconnectAllSensors() async {
    // Disconnect Bluetooth sensors
    for (String sensorId in _connectedBluetoothDevices.keys.toList()) {
      await disconnectBluetoothSensor(sensorId);
    }
    
    // Disconnect WiFi sensors
    for (String sensorId in _wifiSensorEndpoints.keys.toList()) {
      await disconnectWifiSensor(sensorId);
    }
  }

  // ==================== UTILITY METHODS ====================

  String _getSensorTypeFromId(String sensorId) {
    for (String type in _sensorTypes.keys) {
      if (sensorId.toLowerCase().contains(type)) {
        return type;
      }
    }
    return 'unknown';
  }

  String _getSensorUnit(String sensorId) {
    String type = _getSensorTypeFromId(sensorId);
    return _sensorTypes[type]?['unit'] ?? 'unknown';
  }

  /// Get sensor configuration
  Map<String, dynamic> getSensorConfiguration(String sensorId) {
    String type = _getSensorTypeFromId(sensorId);
    return _sensorTypes[type] ?? {};
  }

  /// Dispose resources
  void dispose() {
    disconnectAllSensors();
    _sensorDataControllers.values.forEach((controller) => controller.close());
    _sensorDataControllers.clear();
  }
}

/// Sensor data model for real-time updates
class SensorData {
  final String sensorId;
  final double value;
  final DateTime timestamp;
  final String type;
  final String unit;

  SensorData({
    required this.sensorId,
    required this.value,
    required this.timestamp,
    required this.type,
    required this.unit,
  });

  Map<String, dynamic> toMap() {
    return {
      'sensorId': sensorId,
      'value': value,
      'timestamp': timestamp.toIso8601String(),
      'type': type,
      'unit': unit,
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      sensorId: map['sensorId'],
      value: (map['value'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp']),
      type: map['type'],
      unit: map['unit'],
    );
  }
} 