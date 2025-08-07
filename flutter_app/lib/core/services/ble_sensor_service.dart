import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../models/sensor.dart';

class BLESensorService {
  static final BLESensorService _instance = BLESensorService._internal();
  factory BLESensorService() => _instance;
  BLESensorService._internal();

  // BLE characteristics UUIDs for different sensor types
  static const String SERVICE_UUID = "180C"; // Custom service UUID
  static const String TEMPERATURE_CHARACTERISTIC = "2A56"; // Temperature
  static const String HUMIDITY_CHARACTERISTIC = "2A57"; // Humidity
  static const String SOIL_MOISTURE_CHARACTERISTIC = "2A58"; // Soil Moisture
  static const String PH_CHARACTERISTIC = "2A59"; // pH
  static const String NPK_CHARACTERISTIC = "2A5A"; // NPK
  static const String BATTERY_CHARACTERISTIC = "2A19"; // Battery

  BluetoothDevice? _connectedDevice;
  List<BluetoothCharacteristic> _characteristics = [];
  bool _isConnected = false;
  bool _isScanning = false;

  // Stream controllers for real-time data
  final StreamController<Map<String, dynamic>> _sensorDataController = 
      StreamController<Map<String, dynamic>>.broadcast();
  final StreamController<String> _connectionStatusController = 
      StreamController<String>.broadcast();

  // Getters
  bool get isConnected => _isConnected;
  bool get isScanning => _isScanning;
  BluetoothDevice? get connectedDevice => _connectedDevice;
  Stream<Map<String, dynamic>> get sensorDataStream => _sensorDataController.stream;
  Stream<String> get connectionStatusStream => _connectionStatusController.stream;

  // Initialize BLE service
  Future<void> initialize() async {
    try {
      // Check if Bluetooth is available
      if (await FlutterBluePlus.isSupported == false) {
        throw Exception('Bluetooth not supported');
      }

      // Listen to Bluetooth state changes
      FlutterBluePlus.adapterState.listen((state) {
        if (state == BluetoothAdapterState.on) {
          _connectionStatusController.add('Bluetooth is ready');
        } else {
          _connectionStatusController.add('Bluetooth is ${state.toString()}');
        }
      });

      print('BLE Sensor Service initialized');
    } catch (e) {
      print('Error initializing BLE service: $e');
      rethrow;
    }
  }

  // Scan for ESP32 devices
  Future<List<ScanResult>> scanForDevices({Duration timeout = const Duration(seconds: 10)}) async {
    try {
      _isScanning = true;
      _connectionStatusController.add('Scanning for ESP32 devices...');

      // Start scanning
      await FlutterBluePlus.startScan(timeout: timeout);

      // Listen to scan results
      List<ScanResult> esp32Devices = [];
      
      await for (List<ScanResult> results in FlutterBluePlus.scanResults) {
        for (ScanResult result in results) {
          // Look for ESP32 devices (common names)
          if (result.device.name.toLowerCase().contains('esp32') ||
              result.device.name.toLowerCase().contains('sensor') ||
              result.device.name.toLowerCase().contains('agri')) {
            esp32Devices.add(result);
          }
        }
      }

      _isScanning = false;
      _connectionStatusController.add('Found ${esp32Devices.length} ESP32 devices');
      return esp32Devices;
    } catch (e) {
      _isScanning = false;
      print('Error scanning for devices: $e');
      _connectionStatusController.add('Error scanning: $e');
      return [];
    }
  }

  // Connect to ESP32 device
  Future<bool> connectToDevice(BluetoothDevice device) async {
    try {
      _connectionStatusController.add('Connecting to ${device.name}...');
      
      await device.connect(timeout: const Duration(seconds: 10));
      _connectedDevice = device;
      _isConnected = true;
      
      _connectionStatusController.add('Connected to ${device.name}');
      
      // Discover services
      await _discoverServices(device);
      
      return true;
    } catch (e) {
      print('Error connecting to device: $e');
      _connectionStatusController.add('Connection failed: $e');
      return false;
    }
  }

  // Discover services and characteristics
  Future<void> _discoverServices(BluetoothDevice device) async {
    try {
      List<BluetoothService> services = await device.discoverServices();
      
      for (BluetoothService service in services) {
        if (service.uuid.toString().toUpperCase().contains(SERVICE_UUID)) {
          _characteristics = service.characteristics;
          _connectionStatusController.add('Services discovered');
          break;
        }
      }
    } catch (e) {
      print('Error discovering services: $e');
    }
  }

  // Subscribe to sensor data
  Future<void> subscribeToSensorData() async {
    if (!_isConnected || _characteristics.isEmpty) {
      print('Not connected or no characteristics found');
      return;
    }

    try {
      for (BluetoothCharacteristic characteristic in _characteristics) {
        if (characteristic.properties.notify) {
          await characteristic.setNotifyValue(true);
          
          // Listen to characteristic value changes
          characteristic.value.listen((value) {
            _processSensorData(characteristic.uuid.toString(), value);
          });
        }
      }
      
      _connectionStatusController.add('Subscribed to sensor data');
    } catch (e) {
      print('Error subscribing to sensor data: $e');
    }
  }

  // Process incoming sensor data
  void _processSensorData(String characteristicUuid, List<int> value) {
    try {
      String data = String.fromCharCodes(value);
      Map<String, dynamic> sensorData = json.decode(data);
      
      // Add timestamp
      sensorData['timestamp'] = DateTime.now().toIso8601String();
      sensorData['characteristic'] = characteristicUuid;
      
      _sensorDataController.add(sensorData);
    } catch (e) {
      print('Error processing sensor data: $e');
    }
  }

  // Read sensor data manually
  Future<Map<String, dynamic>?> readSensorData(String sensorType) async {
    if (!_isConnected) return null;

    try {
      String characteristicUuid = _getCharacteristicUuid(sensorType);
      BluetoothCharacteristic? characteristic = _characteristics
          .where((c) => c.uuid.toString().toUpperCase().contains(characteristicUuid))
          .firstOrNull;

      if (characteristic != null) {
        List<int> value = await characteristic.read();
        String data = String.fromCharCodes(value);
        return json.decode(data);
      }
    } catch (e) {
      print('Error reading sensor data: $e');
    }
    return null;
  }

  // Get characteristic UUID for sensor type
  String _getCharacteristicUuid(String sensorType) {
    switch (sensorType.toLowerCase()) {
      case 'temperature':
        return TEMPERATURE_CHARACTERISTIC;
      case 'humidity':
        return HUMIDITY_CHARACTERISTIC;
      case 'soil_moisture':
        return SOIL_MOISTURE_CHARACTERISTIC;
      case 'ph':
        return PH_CHARACTERISTIC;
      case 'npk':
        return NPK_CHARACTERISTIC;
      case 'battery':
        return BATTERY_CHARACTERISTIC;
      default:
        return TEMPERATURE_CHARACTERISTIC;
    }
  }

  // Send command to ESP32
  Future<bool> sendCommand(String command) async {
    if (!_isConnected || _characteristics.isEmpty) return false;

    try {
      // Find a writable characteristic
      BluetoothCharacteristic? writableCharacteristic = _characteristics
          .where((c) => c.properties.write || c.properties.writeWithoutResponse)
          .firstOrNull;

      if (writableCharacteristic != null) {
        List<int> commandBytes = utf8.encode(command);
        await writableCharacteristic.write(commandBytes);
        return true;
      }
    } catch (e) {
      print('Error sending command: $e');
    }
    return false;
  }

  // Disconnect from device
  Future<void> disconnect() async {
    try {
      if (_connectedDevice != null) {
        await _connectedDevice!.disconnect();
      }
      _connectedDevice = null;
      _isConnected = false;
      _characteristics.clear();
      _connectionStatusController.add('Disconnected');
    } catch (e) {
      print('Error disconnecting: $e');
    }
  }

  // Convert BLE data to Sensor model
  Sensor bleDataToSensor(Map<String, dynamic> bleData) {
    return Sensor(
      id: bleData['deviceId'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: bleData['name'] ?? 'ESP32 Sensor',
      type: bleData['type'] ?? 'temperature',
      fieldId: bleData['fieldId'] ?? '',
      location: bleData['location'] ?? 'Unknown',
      currentValue: (bleData['value'] ?? 0.0).toDouble(),
      unit: bleData['unit'] ?? '',
      status: _isConnected ? 'Online' : 'Offline',
      lastReading: DateTime.now(),
      readings: bleData['readings'] ?? {},
      isActive: true,
    );
  }

  // Dispose resources
  void dispose() {
    _sensorDataController.close();
    _connectionStatusController.close();
    disconnect();
  }
} 