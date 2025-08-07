import 'dart:async';
import 'package:flutter/material.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/services/sensor_connectivity_service.dart';
import '../../../../core/services/sensor_service.dart';
import 'package:intl/intl.dart';
import '../../../../core/utils/localization_helper.dart';

class SensorManagementPage extends StatefulWidget {
  const SensorManagementPage({super.key});

  @override
  State<SensorManagementPage> createState() => _SensorManagementPageState();
}

class _SensorManagementPageState extends State<SensorManagementPage> {
  final SensorConnectivityService _connectivityService = SensorConnectivityService();
  final SensorService _sensorService = SensorService();
  
  bool _isScanningBluetooth = false;
  bool _isScanningWifi = false;
  bool _isConnecting = false;
  
  List<BluetoothDevice> _bluetoothSensors = [];
  List<Map<String, dynamic>> _wifiSensors = [];
  Map<String, String> _connectedSensors = {};
  Map<String, SensorData> _sensorData = {};
  
  StreamSubscription? _sensorDataSubscription;

  @override
  void initState() {
    super.initState();
    _loadConnectedSensors();
    _startSensorDataListening();
  }

  @override
  void dispose() {
    _sensorDataSubscription?.cancel();
    super.dispose();
  }

  void _loadConnectedSensors() {
    setState(() {
      _connectedSensors = _connectivityService.getConnectedSensors();
    });
  }

  void _startSensorDataListening() {
    _sensorDataSubscription?.cancel();
    _sensorDataSubscription = Stream.periodic(Duration(seconds: 2)).listen((_) {
      _updateSensorData();
    });
  }

  void _updateSensorData() {
    // Update sensor data from connected sensors
    for (String sensorId in _connectedSensors.keys) {
      _connectivityService.getSensorDataStream(sensorId).listen((data) {
        setState(() {
          _sensorData[sensorId] = data;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: Text(context.l10n?.sensorManagement ?? 'Sensor Management'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadConnectedSensors,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildConnectionStatusCard(isDarkMode),
            const SizedBox(height: 16),
            _buildScanSection(isDarkMode),
            const SizedBox(height: 16),
            _buildConnectedSensorsSection(isDarkMode),
            const SizedBox(height: 16),
            _buildSensorDataSection(isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionStatusCard(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.sensors,
                  color: Colors.teal,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Sensor Connection Status',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatusIndicator(
                  'Bluetooth',
                  _isScanningBluetooth || _isConnecting,
                  Colors.blue,
                  isDarkMode,
                ),
                const SizedBox(width: 16),
                _buildStatusIndicator(
                  'WiFi',
                  _isScanningWifi || _isConnecting,
                  Colors.green,
                  isDarkMode,
                ),
                const SizedBox(width: 16),
                _buildStatusIndicator(
                  'Connected',
                  _connectedSensors.isNotEmpty,
                  Colors.orange,
                  isDarkMode,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${_connectedSensors.length} sensors connected',
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(String label, bool isActive, Color color, bool isDarkMode) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive ? color.withOpacity(0.2) : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? color : Colors.grey.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(
              isActive ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isActive ? color : Colors.grey,
              size: 20,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isActive ? color : (isDarkMode ? Colors.white70 : Colors.grey[600]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Scan for Sensors',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanningBluetooth ? null : _scanBluetoothSensors,
                    icon: _isScanningBluetooth
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.bluetooth),
                    label: Text(_isScanningBluetooth ? 'Scanning...' : 'Bluetooth'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanningWifi ? null : _scanWifiSensors,
                    icon: _isScanningWifi
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.wifi),
                    label: Text(_isScanningWifi ? 'Scanning...' : 'WiFi'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            if (_bluetoothSensors.isNotEmpty || _wifiSensors.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildDiscoveredSensorsSection(isDarkMode),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDiscoveredSensorsSection(bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discovered Sensors',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDarkMode ? Colors.white : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        if (_bluetoothSensors.isNotEmpty) ...[
          Text(
            'Bluetooth Sensors',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          ..._bluetoothSensors.map((device) => _buildBluetoothSensorCard(device, isDarkMode)),
        ],
        if (_wifiSensors.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            'WiFi Sensors',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDarkMode ? Colors.white70 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          ..._wifiSensors.map((sensor) => _buildWifiSensorCard(sensor, isDarkMode)),
        ],
      ],
    );
  }

  Widget _buildBluetoothSensorCard(BluetoothDevice device, bool isDarkMode) {
    final isConnected = _connectedSensors.values.any((name) => name.contains(device.platformName));
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
      child: ListTile(
        leading: Icon(
          Icons.bluetooth,
          color: isConnected ? Colors.green : Colors.blue,
        ),
        title: Text(
          device.platformName.isNotEmpty ? device.platformName : 'Unknown Device',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          device.remoteId.toString(),
          style: TextStyle(
            color: isDarkMode ? Colors.white70 : Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: ElevatedButton(
          onPressed: isConnected ? null : () => _connectToBluetoothSensor(device),
          child: Text(isConnected ? 'Connected' : 'Connect'),
          style: ElevatedButton.styleFrom(
            backgroundColor: isConnected ? Colors.grey : Colors.blue,
            foregroundColor: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildWifiSensorCard(Map<String, dynamic> sensor, bool isDarkMode) {
    final sensorId = sensor['id'] as String;
    final isConnected = _connectedSensors.containsKey(sensorId);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
      child: ListTile(
        leading: Icon(
          Icons.wifi,
          color: isConnected ? Colors.green : Colors.green,
        ),
        title: Text(
          sensor['name'] as String? ?? 'Unknown Sensor',
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          '${sensor['ip']}:${sensor['port']}',
          style: TextStyle(
            color: isDarkMode ? Colors.white70 : Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: ElevatedButton(
          onPressed: isConnected ? null : () => _connectToWifiSensor(sensor),
          child: Text(isConnected ? 'Connected' : 'Connect'),
          style: ElevatedButton.styleFrom(
            backgroundColor: isConnected ? Colors.grey : Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildConnectedSensorsSection(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.link,
                  color: Colors.green,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Connected Sensors',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
                const Spacer(),
                if (_connectedSensors.isNotEmpty)
                  TextButton(
                    onPressed: _disconnectAllSensors,
                    child: Text(context.l10n?.disconnectAll ?? 'Disconnect All'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (_connectedSensors.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.sensors_off,
                        size: 48,
                        color: isDarkMode ? Colors.white70 : Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No sensors connected',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                      Text(
                        'Scan for sensors to connect',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.white54 : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              ..._connectedSensors.entries.map((entry) => 
                _buildConnectedSensorCard(entry.key, entry.value, isDarkMode)
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectedSensorCard(String sensorId, String sensorInfo, bool isDarkMode) {
    final sensorData = _sensorData[sensorId];
    final isBluetooth = sensorInfo.contains('Bluetooth');
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
      child: ListTile(
        leading: Icon(
          isBluetooth ? Icons.bluetooth : Icons.wifi,
          color: Colors.green,
        ),
        title: Text(
          sensorInfo,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: sensorData != null
            ? Text(
                '${sensorData.value.toStringAsFixed(2)} ${sensorData.unit}',
                style: TextStyle(
                  color: isDarkMode ? Colors.white70 : Colors.grey[600],
                  fontSize: 12,
                ),
              )
            : Text(
                'No data',
                style: TextStyle(
                  color: isDarkMode ? Colors.white54 : Colors.grey[500],
                  fontSize: 12,
                ),
              ),
        trailing: IconButton(
          onPressed: () => _disconnectSensor(sensorId),
          icon: const Icon(Icons.link_off),
          color: Colors.red,
        ),
      ),
    );
  }

  Widget _buildSensorDataSection(bool isDarkMode) {
    if (_sensorData.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.analytics,
                  color: Colors.orange,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Real-time Sensor Data',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ..._sensorData.entries.map((entry) => 
              _buildSensorDataCard(entry.key, entry.value, isDarkMode)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSensorDataCard(String sensorId, SensorData data, bool isDarkMode) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              _getSensorIcon(data.type),
              color: _getSensorColor(data.type),
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${data.type.toUpperCase()} Sensor',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    '${data.value.toStringAsFixed(2)} ${data.unit}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getSensorColor(data.type),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  DateFormat('HH:mm:ss').format(data.timestamp),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDarkMode ? Colors.white54 : Colors.grey[500],
                  ),
                ),
                Text(
                  'Live',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ==================== ACTION METHODS ====================

  Future<void> _scanBluetoothSensors() async {
    setState(() {
      _isScanningBluetooth = true;
      _bluetoothSensors.clear();
    });

    try {
      final sensors = await _connectivityService.scanForBluetoothSensors();
      setState(() {
        _bluetoothSensors = sensors;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text(context.l10n?.errorScanningBluetooth(e.toString()) ?? 'Error scanning Bluetooth: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isScanningBluetooth = false;
      });
    }
  }

  Future<void> _scanWifiSensors() async {
    setState(() {
      _isScanningWifi = true;
      _wifiSensors.clear();
    });

    try {
      final sensors = await _connectivityService.scanForWifiSensors();
      setState(() {
        _wifiSensors = sensors;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n?.errorScanningWifi(e.toString()) ?? 'Error scanning WiFi: ${e.toString()}')),
      );
    } finally {
      setState(() {
        _isScanningWifi = false;
      });
    }
  }

  Future<void> _connectToBluetoothSensor(BluetoothDevice device) async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final sensorId = 'bluetooth_${device.remoteId}';
      final success = await _connectivityService.connectToBluetoothSensor(device, sensorId);
      
      if (success) {
        _loadConnectedSensors();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n?.connectedToDevice(device.platformName) ?? 'Connected to ${device.platformName}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n?.failedToConnectToDevice(device.platformName) ?? 'Failed to connect to ${device.platformName}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error connecting: $e')),
      );
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  Future<void> _connectToWifiSensor(Map<String, dynamic> sensor) async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final sensorId = sensor['id'] as String;
      final ip = sensor['ip'] as String;
      final port = sensor['port'] as int;
      
      final success = await _connectivityService.connectToWifiSensor(ip, port, sensorId);
      
      if (success) {
        _loadConnectedSensors();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n?.connectedToSensor(sensor['name']) ?? 'Connected to sensor ${sensor['name']}')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n?.failedToConnectToSensor(sensor['name']) ?? 'Failed to connect to sensor ${sensor['name']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error connecting: $e')),
      );
    } finally {
      setState(() {
        _isConnecting = false;
      });
    }
  }

  Future<void> _disconnectSensor(String sensorId) async {
    try {
      if (_connectedSensors[sensorId]?.contains('Bluetooth') == true) {
        await _connectivityService.disconnectBluetoothSensor(sensorId);
      } else {
        await _connectivityService.disconnectWifiSensor(sensorId);
      }
      
      _loadConnectedSensors();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n?.disconnectedFromSensor ?? 'Disconnected from sensor')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error disconnecting: $e')),
      );
    }
  }

  Future<void> _disconnectAllSensors() async {
    try {
      await _connectivityService.disconnectAllSensors();
      _loadConnectedSensors();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n?.disconnectedFromAllSensors ?? 'Disconnected from all sensors')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error disconnecting: $e')),
      );
    }
  }

  // ==================== UTILITY METHODS ====================

  IconData _getSensorIcon(String type) {
    switch (type.toLowerCase()) {
      case 'soil_moisture':
        return Icons.water_drop;
      case 'temperature':
        return Icons.thermostat;
      case 'humidity':
        return Icons.opacity;
      case 'ph':
        return Icons.science;
      case 'nitrogen':
        return Icons.eco;
      default:
        return Icons.sensors;
    }
  }

  Color _getSensorColor(String type) {
    switch (type.toLowerCase()) {
      case 'soil_moisture':
        return Colors.blue;
      case 'temperature':
        return Colors.red;
      case 'humidity':
        return Colors.cyan;
      case 'ph':
        return Colors.purple;
      case 'nitrogen':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }
} 