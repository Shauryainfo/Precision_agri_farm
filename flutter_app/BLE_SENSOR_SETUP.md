# ESP32 BLE Sensor Integration Guide

## Overview
This guide explains how to connect ESP32-based sensors to the Precision Agri Farm Flutter app using Bluetooth Low Energy (BLE).

## Features Added
✅ **BLE Device Scanning** - Scan for ESP32 devices in range  
✅ **Real-time Data Streaming** - Live sensor data from ESP32 to Flutter app  
✅ **Multiple Sensor Support** - Temperature, Humidity, Soil Moisture, pH, NPK  
✅ **Connection Management** - Connect/disconnect with status indicators  
✅ **Data Visualization** - Real-time sensor readings in the app  
✅ **Existing Functionality Preserved** - All original sensor features remain intact  

## Hardware Requirements

### ESP32 Setup
- **ESP32 Development Board** (ESP32-WROOM-32 or similar)
- **DHT22 Temperature & Humidity Sensor**
- **Soil Moisture Sensor** (Capacitive or Resistive)
- **pH Sensor** (Analog pH sensor module)
- **NPK Sensor** (Soil nutrient sensor)
- **Breadboard and Jumper Wires**
- **USB Cable** for programming

### Wiring Diagram
```
ESP32 Pin    Sensor
GPIO 4    →  DHT22 Data
GPIO 34   →  Soil Moisture Sensor (ADC1_CH6)
GPIO 35   →  pH Sensor (ADC1_CH7)
GPIO 36   →  NPK Sensor (ADC1_CH0)
3.3V      →  VCC (All sensors)
GND       →  GND (All sensors)
```

## Software Setup

### 1. ESP32 Arduino Code
1. Open Arduino IDE
2. Install required libraries:
   - `BLEDevice` (included with ESP32 board)
   - `DHT sensor library` by Adafruit
3. Copy the provided `esp32_ble_sensor_code.ino` file
4. Select your ESP32 board and port
5. Upload the code to ESP32

### 2. Flutter App Setup
The BLE functionality is already integrated into the existing sensor page. No additional setup required.

## Usage Instructions

### Connecting ESP32 Sensors

1. **Power up your ESP32** with the uploaded code
2. **Open the Precision Agri Farm app**
3. **Navigate to Sensors** (bottom navigation)
4. **Tap the Bluetooth icon** (🔍) in the top-right corner
5. **Tap "Scan"** to search for ESP32 devices
6. **Select your ESP32 device** from the list
7. **Tap "Connect"** to establish connection

### Real-time Data
Once connected:
- **Connection status** is shown at the top
- **Latest sensor data** appears in a blue box
- **All sensors** are automatically added to the sensor list
- **Real-time updates** every 5 seconds

### Sensor Types Supported
| Sensor | Measurement | Unit | Status |
|--------|-------------|------|--------|
| Temperature | Air temperature | °C | ✅ Working |
| Humidity | Relative humidity | % | ✅ Working |
| Soil Moisture | Soil water content | Raw/Percentage | ✅ Working |
| pH | Soil acidity | pH | ✅ Working |
| NPK | Soil nutrients | Raw values | ✅ Working |
| Battery | Device battery | % | ✅ Working |

## Troubleshooting

### Common Issues

**1. Device Not Found**
- Ensure ESP32 is powered on
- Check if BLE is enabled on your phone
- Verify the ESP32 code is uploaded correctly
- Try restarting the ESP32

**2. Connection Fails**
- Move closer to the ESP32 (BLE range: ~10-50m)
- Check if another device is connected
- Restart the Flutter app
- Verify Bluetooth permissions

**3. No Sensor Data**
- Check sensor wiring
- Verify sensor power supply
- Check Serial Monitor for ESP32 debug info
- Ensure sensors are properly calibrated

**4. App Crashes**
- Grant location permission (required for BLE on Android)
- Grant Bluetooth permission
- Restart the app
- Check device compatibility

### Debug Information

**ESP32 Serial Monitor Output:**
```
Starting ESP32 BLE Sensor...
BLE Advertising started
Waiting for Flutter app to connect...
Device connected
=== Sensor Readings ===
Temperature: 25.6°C
Humidity: 65.2%
Soil Moisture: 2048
pH: 6.8
NPK: 1024
Battery: 95%
======================
```

**Flutter App Logs:**
- Check console for BLE connection status
- Monitor sensor data stream
- Verify data processing

## Customization

### Adding New Sensors
1. **Modify ESP32 code:**
   - Add new sensor pin definition
   - Create new BLE characteristic
   - Add sensor reading function
   - Update data transmission

2. **Update Flutter app:**
   - Add new characteristic UUID
   - Update sensor type mapping
   - Add new sensor icon/color

### Calibration
Each sensor may need calibration for accurate readings:

**pH Sensor:**
```cpp
// Replace with your calibration values
float voltage = (rawValue / 4095.0) * 3.3;
float ph = 7.0 - ((voltage - 1.65) * 2.5);
```

**Soil Moisture:**
```cpp
// Convert raw ADC to percentage
int percentage = map(rawValue, 4095, 0, 0, 100);
```

**NPK Sensor:**
```cpp
// Add your specific calibration formula
float voltage = (rawValue / 4095.0) * 3.3;
```

## Security Considerations

### BLE Security
- **Pairing:** ESP32 doesn't require pairing for basic functionality
- **Data Encryption:** Consider implementing BLE security for sensitive data
- **Access Control:** Add authentication if needed

### Best Practices
- **Regular Updates:** Keep ESP32 firmware updated
- **Network Isolation:** Use dedicated network for IoT devices
- **Data Validation:** Validate sensor data before processing
- **Error Handling:** Implement proper error handling

## Performance Optimization

### Battery Life
- **Update Interval:** Adjust sensor reading frequency
- **Sleep Mode:** Implement ESP32 deep sleep
- **Power Management:** Use efficient sensors

### Data Management
- **Local Storage:** Store sensor data locally
- **Cloud Sync:** Sync important data to cloud
- **Data Compression:** Compress data for transmission

## Support

### Documentation
- [ESP32 BLE Documentation](https://docs.espressif.com/projects/esp-idf/en/latest/esp32/api-guides/bluetooth.html)
- [Flutter Blue Plus](https://pub.dev/packages/flutter_blue_plus)
- [DHT Sensor Library](https://github.com/adafruit/DHT-sensor-library)

### Community
- ESP32 Forum
- Flutter Community
- IoT Development Groups

## Changelog

### Version 1.0.0
- ✅ Initial BLE sensor integration
- ✅ Real-time data streaming
- ✅ Multiple sensor support
- ✅ Connection management
- ✅ UI improvements

### Future Enhancements
- 🔄 Multi-device support
- 🔄 Data logging and analytics
- 🔄 Remote configuration
- 🔄 Alert system integration
- 🔄 Advanced calibration tools 