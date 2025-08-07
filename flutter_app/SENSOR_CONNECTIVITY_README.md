# Real Sensor Connectivity System - Precision Agri Farm

## Overview
The Real Sensor Connectivity System enables the Precision Agri Farm app to connect with actual IoT sensors via Bluetooth and WiFi, providing real-time data instead of simulated values. This system supports both Bluetooth Low Energy (BLE) sensors and WiFi-enabled sensors.

## Features

### 🔵 Bluetooth Sensor Support
- **Automatic Discovery**: Scans for BLE sensors in range
- **Smart Recognition**: Identifies agricultural sensors by name patterns
- **Real-time Data**: Continuous data streaming from connected sensors
- **Multiple Sensors**: Support for multiple simultaneous connections
- **Auto-reconnection**: Handles connection drops gracefully

### 📶 WiFi Sensor Support
- **Network Scanning**: Discovers sensors on local WiFi network
- **HTTP API Integration**: Connects to sensors with REST APIs
- **Polling System**: Regular data updates from WiFi sensors
- **Port Detection**: Automatically finds sensor endpoints
- **JSON Data Parsing**: Handles various sensor data formats

### 🔄 Unified Interface
- **Single Management Page**: Manage both Bluetooth and WiFi sensors
- **Real-time Monitoring**: Live data display with timestamps
- **Connection Status**: Visual indicators for connection health
- **Data Streaming**: Continuous updates to AI recommendations

## Supported Sensor Types

### Soil Sensors
- **Soil Moisture**: Capacitive and resistive moisture sensors
- **Soil pH**: pH measurement sensors
- **Soil Temperature**: Underground temperature monitoring
- **NPK Sensors**: Nitrogen, Phosphorus, Potassium levels

### Environmental Sensors
- **Air Temperature**: Ambient temperature monitoring
- **Humidity**: Relative humidity sensors
- **Light Intensity**: Solar radiation and light sensors
- **Wind Speed**: Anemometer integration

### Water Sensors
- **Water Level**: Reservoir and irrigation monitoring
- **Water Quality**: pH, conductivity, turbidity
- **Flow Rate**: Irrigation system flow monitoring

## Technical Architecture

### Core Components

#### 1. SensorConnectivityService
```dart
class SensorConnectivityService {
  // Bluetooth sensor management
  Future<List<BluetoothDevice>> scanForBluetoothSensors();
  Future<bool> connectToBluetoothSensor(BluetoothDevice device, String sensorId);
  Future<void> disconnectBluetoothSensor(String sensorId);
  
  // WiFi sensor management
  Future<List<Map<String, dynamic>>> scanForWifiSensors();
  Future<bool> connectToWifiSensor(String ip, int port, String sensorId);
  Future<void> disconnectWifiSensor(String sensorId);
  
  // Unified interface
  Stream<SensorData> getSensorDataStream(String sensorId);
  Map<String, String> getConnectedSensors();
}
```

#### 2. SensorManagementPage
- **Connection Status**: Real-time connection indicators
- **Sensor Discovery**: Scan for available sensors
- **Connection Management**: Connect/disconnect sensors
- **Live Data Display**: Real-time sensor readings
- **Data Visualization**: Charts and graphs for sensor data

### Data Flow
```
Real Sensors → Connectivity Service → Sensor Service → AI Service → Recommendations
     ↓              ↓                    ↓              ↓              ↓
Bluetooth/WiFi → Data Processing → Firebase Storage → AI Analysis → UI Updates
```

## Setup Instructions

### 1. Dependencies Installation
Add these dependencies to `pubspec.yaml`:
```yaml
dependencies:
  flutter_blue_plus: ^1.31.15
  network_info_plus: ^4.1.0
```

### 2. Platform Permissions

#### Android Permissions
Add to `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
<uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
<uses-permission android:name="android.permission.INTERNET" />
```

#### iOS Permissions
Add to `ios/Runner/Info.plist`:
```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>This app uses Bluetooth to connect to agricultural sensors</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>This app uses Bluetooth to connect to agricultural sensors</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app uses location to find nearby sensors</string>
```

### 3. Sensor Configuration

#### Bluetooth Sensor Setup
1. **Enable Bluetooth**: Turn on device Bluetooth
2. **Sensor Discovery**: Use "Scan Bluetooth" button
3. **Connection**: Tap "Connect" on discovered sensors
4. **Data Verification**: Check real-time data display

#### WiFi Sensor Setup
1. **Network Connection**: Connect to same WiFi as sensors
2. **Sensor Discovery**: Use "Scan WiFi" button
3. **Endpoint Configuration**: Sensors should expose REST APIs:
   ```
   GET /sensor/info - Sensor information
   GET /sensor/status - Connection status
   GET /sensor/data - Current sensor data
   ```

## Sensor API Specifications

### WiFi Sensor REST API
Sensors should implement these endpoints:

#### 1. Sensor Information
```
GET /sensor/info
Response: {
  "id": "sensor_001",
  "name": "Soil Moisture Sensor",
  "type": "soil_moisture",
  "version": "1.0.0"
}
```

#### 2. Connection Status
```
GET /sensor/status
Response: {
  "status": "online",
  "timestamp": "2024-01-01T12:00:00Z"
}
```

#### 3. Sensor Data
```
GET /sensor/data
Response: {
  "value": 45.2,
  "unit": "%",
  "type": "soil_moisture",
  "timestamp": "2024-01-01T12:00:00Z"
}
```

### Bluetooth Sensor Protocol
Bluetooth sensors should use standard BLE services:

#### Environmental Sensing Service (0x1812)
- **Temperature**: Characteristic 0x2A6E
- **Humidity**: Characteristic 0x2A6F
- **Custom Data**: Custom characteristics for sensor-specific data

## Usage Examples

### 1. Connect to Bluetooth Sensor
```dart
final connectivityService = SensorConnectivityService();

// Scan for sensors
final sensors = await connectivityService.scanForBluetoothSensors();

// Connect to first found sensor
if (sensors.isNotEmpty) {
  final success = await connectivityService.connectToBluetoothSensor(
    sensors.first,
    'soil_moisture_001',
  );
  
  if (success) {
    print('Connected to sensor!');
  }
}
```

### 2. Connect to WiFi Sensor
```dart
// Scan for WiFi sensors
final wifiSensors = await connectivityService.scanForWifiSensors();

// Connect to specific sensor
if (wifiSensors.isNotEmpty) {
  final sensor = wifiSensors.first;
  final success = await connectivityService.connectToWifiSensor(
    sensor['ip'],
    sensor['port'],
    sensor['id'],
  );
}
```

### 3. Listen to Real-time Data
```dart
// Get data stream for specific sensor
connectivityService.getSensorDataStream('sensor_001').listen((data) {
  print('${data.type}: ${data.value} ${data.unit}');
  
  // Update AI recommendations with real data
  aiService.updateSensorData(data);
});
```

## Sensor Integration Guide

### Custom Sensor Development

#### 1. Bluetooth Sensor
```cpp
// Arduino example for BLE soil moisture sensor
#include <BLEDevice.h>
#include <BLEServer.h>
#include <BLEUtils.h>
#include <BLE2902.h>

BLEServer* pServer = NULL;
BLECharacteristic* pCharacteristic = NULL;
bool deviceConnected = false;

void setup() {
  Serial.begin(115200);
  
  // Create BLE device
  BLEDevice::init("Soil_Moisture_Sensor");
  pServer = BLEDevice::createServer();
  
  // Create service
  BLEService *pService = pServer->createService(BLEUUID("1812"));
  
  // Create characteristic
  pCharacteristic = pService->createCharacteristic(
    BLEUUID("2A6E"),
    BLECharacteristic::PROPERTY_READ |
    BLECharacteristic::PROPERTY_NOTIFY
  );
  
  pService->start();
  BLEAdvertising *pAdvertising = BLEDevice::getAdvertising();
  pAdvertising->addServiceUUID("1812");
  pAdvertising->start();
}

void loop() {
  // Read sensor data
  int moistureValue = analogRead(A0);
  
  // Update characteristic value
  pCharacteristic->setValue((uint8_t*)&moistureValue, 2);
  pCharacteristic->notify();
  
  delay(5000);
}
```

#### 2. WiFi Sensor
```python
# Python Flask example for WiFi sensor
from flask import Flask, jsonify
import time
import random

app = Flask(__name__)

@app.route('/sensor/info')
def sensor_info():
    return jsonify({
        'id': 'soil_moisture_001',
        'name': 'Soil Moisture Sensor',
        'type': 'soil_moisture',
        'version': '1.0.0'
    })

@app.route('/sensor/status')
def sensor_status():
    return jsonify({
        'status': 'online',
        'timestamp': time.strftime('%Y-%m-%dT%H:%M:%SZ')
    })

@app.route('/sensor/data')
def sensor_data():
    # Simulate sensor reading
    moisture = random.uniform(30, 80)
    return jsonify({
        'value': round(moisture, 2),
        'unit': '%',
        'type': 'soil_moisture',
        'timestamp': time.strftime('%Y-%m-%dT%H:%M:%SZ')
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=8080)
```

## Troubleshooting

### Bluetooth Issues
1. **No sensors found**:
   - Check Bluetooth is enabled
   - Ensure sensors are in pairing mode
   - Verify location permissions

2. **Connection fails**:
   - Check sensor battery level
   - Ensure sensor is not connected to another device
   - Try restarting Bluetooth

3. **Data not updating**:
   - Check sensor is within range
   - Verify sensor is sending data
   - Check app permissions

### WiFi Issues
1. **No sensors discovered**:
   - Ensure device and sensors are on same network
   - Check firewall settings
   - Verify sensor IP addresses

2. **Connection timeout**:
   - Check network connectivity
   - Verify sensor endpoints are correct
   - Check sensor is powered on

3. **Data format errors**:
   - Verify sensor API responses
   - Check JSON format
   - Ensure required fields are present

## Performance Optimization

### 1. Connection Management
- **Connection Pooling**: Reuse connections when possible
- **Auto-reconnection**: Handle connection drops automatically
- **Connection Limits**: Prevent too many simultaneous connections

### 2. Data Processing
- **Batch Updates**: Group sensor data updates
- **Data Validation**: Validate sensor data before processing
- **Error Handling**: Graceful handling of sensor errors

### 3. Battery Optimization
- **Smart Polling**: Adjust polling frequency based on sensor type
- **Sleep Modes**: Put sensors to sleep when not needed
- **Data Compression**: Compress sensor data for transmission

## Security Considerations

### 1. Data Encryption
- **BLE Encryption**: Use encrypted BLE connections
- **HTTPS**: Use HTTPS for WiFi sensor communication
- **Data Validation**: Validate all incoming sensor data

### 2. Access Control
- **Authentication**: Implement sensor authentication
- **Authorization**: Control sensor access permissions
- **Audit Logging**: Log all sensor interactions

### 3. Network Security
- **Firewall Rules**: Restrict sensor network access
- **VPN Support**: Use VPN for remote sensor access
- **Certificate Validation**: Validate SSL certificates

## Future Enhancements

### 1. Advanced Protocols
- **MQTT Support**: Add MQTT protocol for sensors
- **LoRaWAN Integration**: Support LoRaWAN sensors
- **5G Connectivity**: Future 5G sensor support

### 2. Sensor Intelligence
- **Edge Computing**: Process data on sensors
- **Machine Learning**: Local ML on sensors
- **Predictive Maintenance**: Sensor health monitoring

### 3. Scalability
- **Sensor Clusters**: Support for sensor networks
- **Load Balancing**: Distribute sensor connections
- **Cloud Integration**: Direct cloud sensor connections

## Support

For sensor integration support:
1. Check the troubleshooting section above
2. Review sensor manufacturer documentation
3. Test with provided example code
4. Contact development team for custom integrations

---

**Status**: ✅ Production Ready with Real Sensor Support
**Last Updated**: Current
**Version**: 1.0.0 