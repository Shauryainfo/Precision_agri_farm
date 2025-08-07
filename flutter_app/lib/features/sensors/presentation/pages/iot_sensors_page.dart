import 'package:flutter/material.dart';
import 'package:precision_agri_farm/generated/app_localizations.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../../../../core/models/sensor.dart';
import '../../../../core/services/sensor_service.dart';
import '../../../../core/services/ble_sensor_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/localization_helper.dart';

import 'sensor_management_page.dart';

class IoTSensorsPage extends StatefulWidget {
  const IoTSensorsPage({super.key});

  @override
  State<IoTSensorsPage> createState() => _IoTSensorsPageState();
}

class _IoTSensorsPageState extends State<IoTSensorsPage> {
  late final SensorService _sensorService;
  late final BLESensorService _bleService;
  
  List<ScanResult> _discoveredDevices = [];
  bool _isScanning = false;
  String _connectionStatus = 'Not connected';
  Map<String, dynamic>? _lastSensorData;

  @override
  void initState() {
    super.initState();
    _sensorService = SensorService();
    _bleService = BLESensorService();
    _initializeBLE();
  }

  Future<void> _initializeBLE() async {
    try {
      await _bleService.initialize();
      
      // Listen to connection status
      _bleService.connectionStatusStream.listen((status) {
        setState(() {
          _connectionStatus = status;
        });
      });

      // Listen to sensor data
      _bleService.sensorDataStream.listen((data) {
        setState(() {
          _lastSensorData = data;
        });
        _processBLESensorData(data);
      });
    } catch (e) {
      print('Error initializing BLE: $e');
      setState(() {
        _connectionStatus = 'BLE Error: $e';
      });
    }
  }

  void _processBLESensorData(Map<String, dynamic> data) {
    // Convert BLE data to Sensor and add to sensor service
    final sensor = _bleService.bleDataToSensor(data);
    _sensorService.addSensor(sensor);
  }

  void _addSensor() {
    showDialog(
      context: context,
      builder: (context) {
        final _formKey = GlobalKey<FormState>();
        String name = '';
        String type = 'temperature';
        String location = '';
        return AlertDialog(
          title: const Text('Add Sensor'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                                 // Enhanced Bluetooth Connection Section
                 Container(
                   width: double.infinity,
                   padding: const EdgeInsets.all(16),
                   decoration: BoxDecoration(
                     color: Colors.blue[50],
                     borderRadius: BorderRadius.circular(12),
                     border: Border.all(color: Colors.blue[200]!),
                   ),
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       // Header with icon
                       Row(
                         children: [
                           Icon(Icons.bluetooth_searching, color: Colors.blue[700], size: 28),
                           const SizedBox(width: 12),
                           Expanded(
                             child: Text(
                               '🔌 ${AppLocalizations.of(context)!.connectSensorViaBluetooth}',
                               style: TextStyle(
                                 fontWeight: FontWeight.bold,
                                 color: Colors.blue[700],
                                 fontSize: 18,
                               ),
                             ),
                           ),
                         ],
                       ),
                       
                       const SizedBox(height: 12),
                       
                       // Instructions
                       Container(
                         padding: const EdgeInsets.all(12),
                         decoration: BoxDecoration(
                           color: Colors.white,
                           borderRadius: BorderRadius.circular(8),
                           border: Border.all(color: Colors.blue[100]!),
                         ),
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               '📋 ${AppLocalizations.of(context)!.setupInstructions}',
                               style: TextStyle(
                                 fontWeight: FontWeight.bold,
                                 color: Colors.blue[700],
                                 fontSize: 14,
                               ),
                             ),
                             const SizedBox(height: 6),
                             Text(
                               '‣ ${AppLocalizations.of(context)!.makeSureSensorPoweredOn}',
                               style: TextStyle(
                                 color: Colors.grey[700],
                                 fontSize: 13,
                               ),
                             ),
                             const SizedBox(height: 4),
                             Text(
                               '‣ ${AppLocalizations.of(context)!.tapToScanAndConnect}',
                               style: TextStyle(
                                 color: Colors.grey[700],
                                 fontSize: 13,
                               ),
                             ),
                             const SizedBox(height: 4),
                             Text(
                               '‣ ${AppLocalizations.of(context)!.onceConnectedAutoFill}',
                               style: TextStyle(
                                 color: Colors.grey[700],
                                 fontSize: 13,
                               ),
                             ),
                           ],
                         ),
                       ),
                       
                       const SizedBox(height: 12),
                       
                       // Scan & Connect Button
                       SizedBox(
                         width: double.infinity,
                         child: ElevatedButton.icon(
                           onPressed: () {
                             Navigator.pop(context);
                             _showBLEDevicesDialog();
                           },
                           icon: const Icon(Icons.bluetooth_searching, size: 20),
                           label: Text(
                             AppLocalizations.of(context)!.scanAndConnectSensor,
                             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                           ),
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Colors.blue[600],
                             foregroundColor: Colors.white,
                             padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                             shape: RoundedRectangleBorder(
                               borderRadius: BorderRadius.circular(8),
                             ),
                           ),
                         ),
                       ),
                     ],
                   ),
                 ),
                
                const SizedBox(height: 16),
                
                // Divider with "OR" text
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.grey[300])),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'OR',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(child: Divider(color: Colors.grey[300])),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Manual sensor form
                Text(
                  AppLocalizations.of(context)!.addManualSensor,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.sensorName,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.enterName : null,
                  onSaved: (v) => name = v ?? '',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: type,
                  items: [
                    DropdownMenuItem(value: 'temperature', child: Text(AppLocalizations.of(context)!.temperature)),
                    DropdownMenuItem(value: 'humidity', child: Text(AppLocalizations.of(context)!.humidity)),
                    DropdownMenuItem(value: 'soil_moisture', child: Text(AppLocalizations.of(context)!.soilMoisture)),
                    DropdownMenuItem(value: 'ph', child: Text(AppLocalizations.of(context)!.ph)),
                    DropdownMenuItem(value: 'npk', child: Text(AppLocalizations.of(context)!.npk)),
                  ],
                  onChanged: (v) => type = v ?? 'temperature',
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.type,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context)!.location,
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.isEmpty ? AppLocalizations.of(context)!.enterLocation : null,
                  onSaved: (v) => location = v ?? '',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(context.l10n?.cancel ?? 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  _formKey.currentState!.save();
                  final id = DateTime.now().millisecondsSinceEpoch.toString();
                  final sensor = Sensor(
                    id: id,
                    name: name,
                    type: type,
                    fieldId: '',
                    location: location,
                    currentValue: 0.0,
                    unit: type == 'temperature' ? '°C' : type == 'humidity' ? '%' : '',
                    status: 'Online',
                    lastReading: DateTime.now(),
                    readings: {},
                    isActive: true,
                  );
                  final result = await _sensorService.addSensor(sensor);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(result ? AppLocalizations.of(context)!.sensorAdded : AppLocalizations.of(context)!.failedToAddSensor),
                    ),
                  );
                }
              },
              child: Text(context.l10n?.add ?? 'Add'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _scanForBLEDevices() async {
    setState(() {
      _isScanning = true;
    });

    try {
      final devices = await _bleService.scanForDevices();
      setState(() {
        _discoveredDevices = devices;
        _isScanning = false;
      });
    } catch (e) {
      setState(() {
        _isScanning = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errorScanning(e.toString()))),
      );
    }
  }

     Future<void> _connectToBLEDevice(BluetoothDevice device) async {
     try {
       // Show connection progress
       showDialog(
         context: context,
         barrierDismissible: false,
         builder: (context) => AlertDialog(
           title: Row(
             children: [
               const SizedBox(
                 width: 20,
                 height: 20,
                 child: CircularProgressIndicator(strokeWidth: 2),
               ),
               const SizedBox(width: 12),
               Text(AppLocalizations.of(context)!.connecting),
             ],
           ),
           content: Text(AppLocalizations.of(context)!.connectingToDevice(device.name.isNotEmpty ? device.name : AppLocalizations.of(context)!.esp32Sensor)),
         ),
       );

       final success = await _bleService.connectToDevice(device);
       
       // Close progress dialog
       Navigator.pop(context);
       
       if (success) {
         await _bleService.subscribeToSensorData();
         
         // Show success dialog with auto-fill option
         showDialog(
           context: context,
           builder: (context) => AlertDialog(
             title: Row(
               children: [
                 Icon(Icons.check_circle, color: Colors.green[600]),
                 const SizedBox(width: 8),
                 Text(AppLocalizations.of(context)!.connected),
               ],
             ),
             content: Column(
               mainAxisSize: MainAxisSize.min,
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Text(AppLocalizations.of(context)!.successfullyConnectedToDevice(device.name.isNotEmpty ? device.name : AppLocalizations.of(context)!.esp32Sensor)),
                 const SizedBox(height: 12),
                 Text(
                   AppLocalizations.of(context)!.sensorDataWillBeReceived,
                   style: TextStyle(
                     color: Colors.grey[600],
                     fontSize: 13,
                   ),
                 ),
                 const SizedBox(height: 8),
                 Text(
                   AppLocalizations.of(context)!.sensorWillAppearInList,
                   style: TextStyle(
                     color: Colors.grey[600],
                     fontSize: 13,
                   ),
                 ),
               ],
             ),
             actions: [
               ElevatedButton(
                 onPressed: () => Navigator.pop(context),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: Colors.green[600],
                   foregroundColor: Colors.white,
                 ),
                 child: Text(AppLocalizations.of(context)!.great),
               ),
             ],
           ),
         );
       } else {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(
             content: Text(AppLocalizations.of(context)!.failedToConnectToDeviceError(device.name.isNotEmpty ? device.name : AppLocalizations.of(context)!.esp32Sensor)),
             backgroundColor: Colors.red,
           ),
         );
       }
     } catch (e) {
       // Close progress dialog if still open
       if (Navigator.canPop(context)) {
         Navigator.pop(context);
       }
       
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
                        content: Text(AppLocalizations.of(context)!.connectionError(e.toString())),
           backgroundColor: Colors.red,
         ),
       );
     }
   }

     void _showBLEDevicesDialog() {
     showDialog(
       context: context,
       builder: (context) => AlertDialog(
         title: Row(
           children: [
             Icon(Icons.bluetooth_searching, color: Colors.blue[700]),
             const SizedBox(width: 8),
                                Text(AppLocalizations.of(context)!.esp32SensorDevices),
           ],
         ),
         content: SizedBox(
           width: double.maxFinite,
           child: Column(
             mainAxisSize: MainAxisSize.min,
             children: [
               // Status and instructions
               Container(
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(
                   color: Colors.blue[50],
                   borderRadius: BorderRadius.circular(8),
                 ),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(
                       '🔍 ${AppLocalizations.of(context)!.scanningStatus}',
                       style: TextStyle(
                         fontWeight: FontWeight.bold,
                         color: Colors.blue[700],
                         fontSize: 14,
                       ),
                     ),
                     const SizedBox(height: 4),
                     if (_isScanning)
                       Row(
                         children: [
                           const SizedBox(
                             width: 16,
                             height: 16,
                             child: CircularProgressIndicator(strokeWidth: 2),
                           ),
                           const SizedBox(width: 8),
                           Text(
                             AppLocalizations.of(context)!.scanningForEsp32Sensors,
                             style: TextStyle(
                               color: Colors.blue[700],
                               fontSize: 13,
                             ),
                           ),
                         ],
                       )
                     else
                       Text(
                         AppLocalizations.of(context)!.readyToScanForDevices,
                         style: TextStyle(
                           color: Colors.grey[600],
                           fontSize: 13,
                         ),
                       ),
                   ],
                 ),
               ),
               
               const SizedBox(height: 16),
               
               // Device list
               if (_discoveredDevices.isEmpty && !_isScanning)
                 Container(
                   padding: const EdgeInsets.all(20),
                   child: Column(
                     children: [
                       Icon(Icons.bluetooth_disabled, size: 48, color: Colors.grey[400]),
                       const SizedBox(height: 12),
                       Text(
                         AppLocalizations.of(context)!.noEsp32DevicesFound,
                         style: TextStyle(
                           color: Colors.grey[600],
                           fontSize: 16,
                           fontWeight: FontWeight.w500,
                         ),
                       ),
                       const SizedBox(height: 8),
                       Text(
                         AppLocalizations.of(context)!.makeSureSensorPoweredOnAndInRange,
                         style: TextStyle(
                           color: Colors.grey[500],
                           fontSize: 13,
                         ),
                         textAlign: TextAlign.center,
                       ),
                     ],
                   ),
                 ),
               
               if (_discoveredDevices.isNotEmpty)
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(
                       '📱 ${AppLocalizations.of(context)!.availableSensors}',
                       style: TextStyle(
                         fontWeight: FontWeight.bold,
                         color: Colors.grey[700],
                         fontSize: 14,
                       ),
                     ),
                     const SizedBox(height: 8),
                     ..._discoveredDevices.map((result) => Card(
                       margin: const EdgeInsets.only(bottom: 8),
                       child: ListTile(
                         leading: CircleAvatar(
                           backgroundColor: Colors.blue[100],
                           child: Icon(Icons.sensors, color: Colors.blue[700]),
                         ),
                         title: Text(
                           result.device.name.isNotEmpty 
                               ? result.device.name 
                               : AppLocalizations.of(context)!.esp32Sensor,
                           style: const TextStyle(fontWeight: FontWeight.w600),
                         ),
                         subtitle: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(
                               'ID: ${result.device.id.id}',
                               style: TextStyle(
                                 fontSize: 12,
                                 color: Colors.grey[600],
                               ),
                             ),
                             Text(
                               '${AppLocalizations.of(context)!.signal}: ${result.rssi} dBm',
                               style: TextStyle(
                                 fontSize: 12,
                                 color: Colors.grey[600],
                               ),
                             ),
                           ],
                         ),
                         trailing: ElevatedButton.icon(
                           onPressed: () {
                             Navigator.pop(context);
                             _connectToBLEDevice(result.device);
                           },
                           icon: const Icon(Icons.bluetooth_connected, size: 16),
                           label: Text(AppLocalizations.of(context)!.connect),
                           style: ElevatedButton.styleFrom(
                             backgroundColor: Colors.blue[600],
                             foregroundColor: Colors.white,
                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                           ),
                         ),
                       ),
                     )),
                   ],
                 ),
             ],
           ),
         ),
         actions: [
           TextButton(
             onPressed: () => Navigator.pop(context),
             child: const Text('Cancel'),
           ),
           ElevatedButton.icon(
             onPressed: _scanForBLEDevices,
             icon: const Icon(Icons.search),
             label: Text(_isScanning ? AppLocalizations.of(context)!.scanning : AppLocalizations.of(context)!.scan),
             style: ElevatedButton.styleFrom(
               backgroundColor: Colors.blue[600],
               foregroundColor: Colors.white,
             ),
           ),
         ],
       ),
     );
   }

  void _showAddSensorOptions() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
                 title: Text(context.l10n?.addSensor ?? 'Add Sensor'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text('Add Manual Sensor'),
              onTap: _addSensor,
            ),
            ListTile(
              leading: const Icon(Icons.bluetooth_searching),
              title: const Text('Add ESP32 Sensor'),
              onTap: _showBLEDevicesDialog,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.iotSensors),
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
                 actions: [
           // Add Sensor Button
           IconButton(
             icon: const Icon(Icons.add),
             onPressed: _addSensor,
             tooltip: 'Add sensor',
           ),
         ],
      ),
             body: Column(
         children: [
           // BLE Connection Status - Always visible
           Container(
             width: double.infinity,
             padding: const EdgeInsets.all(16),
             color: _bleService.isConnected ? Colors.green[50] : Colors.orange[50],
             child: Row(
               children: [
                 Icon(
                   _bleService.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                   color: _bleService.isConnected ? Colors.green : Colors.orange,
                   size: 24,
                 ),
                 const SizedBox(width: 8),
                 Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(
                         AppLocalizations.of(context)!.bleStatus(_bleService.isConnected ? AppLocalizations.of(context)!.connected : AppLocalizations.of(context)!.disconnected),
                         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                       ),
                       Text(
                         _connectionStatus,
                         style: TextStyle(
                           fontSize: 12,
                           color: Colors.grey[600],
                         ),
                       ),
                     ],
                   ),
                 ),
                 if (_bleService.isConnected)
                   ElevatedButton(
                     onPressed: () => _bleService.disconnect(),
                     style: ElevatedButton.styleFrom(
                       backgroundColor: Colors.red,
                       foregroundColor: Colors.white,
                     ),
                     child: Text(AppLocalizations.of(context)!.disconnect),
                   ),
               ],
             ),
           ),
          
                     // BLE Sensor Section Header
           Container(
             width: double.infinity,
             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
             color: Colors.blue[50],
             child: Row(
               children: [
                 Icon(Icons.bluetooth, color: Colors.blue[700], size: 20),
                 const SizedBox(width: 8),
                 Text(
                   AppLocalizations.of(context)!.esp32BluetoothSensors,
                   style: TextStyle(
                     fontWeight: FontWeight.bold,
                     color: Colors.blue[700],
                     fontSize: 16,
                   ),
                 ),
               ],
             ),
           ),
           
           // Quick BLE Scan Button - Always visible for easy access
           Container(
             width: double.infinity,
             padding: const EdgeInsets.all(16),
             child: ElevatedButton.icon(
               onPressed: _showBLEDevicesDialog,
               icon: const Icon(Icons.bluetooth_searching),
               label: Text(_bleService.isConnected ? AppLocalizations.of(context)!.manageEsp32Sensors : AppLocalizations.of(context)!.scanForEsp32Sensors),
               style: ElevatedButton.styleFrom(
                 backgroundColor: AppTheme.primaryColor,
                 foregroundColor: Colors.white,
                 padding: const EdgeInsets.symmetric(vertical: 12),
               ),
             ),
           ),
          
          // Last Sensor Data (if connected)
          if (_lastSensorData != null && _bleService.isConnected)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.blue[50],
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.latestBleSensorData,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Type: ${_lastSensorData!['type'] ?? 'Unknown'}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    'Value: ${_lastSensorData!['value'] ?? 'N/A'} ${_lastSensorData!['unit'] ?? ''}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    'Time: ${_lastSensorData!['timestamp'] ?? 'N/A'}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          

          
          // Sensors List
          Expanded(
            child: StreamBuilder<List<Sensor>>(
              stream: _sensorService.getSensorsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final sensors = snapshot.data ?? [];
                if (sensors.isEmpty) {
                                      return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.sensors, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            AppLocalizations.of(context)!.noSensorsFound,
                            style: const TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppLocalizations.of(context)!.addSensorsManuallyOrConnect,
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                }
                return ListView.builder(
                  itemCount: sensors.length,
                  itemBuilder: (context, index) {
                    final sensor = sensors[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getSensorColor(sensor.type),
                          child: Icon(
                            _getSensorIcon(sensor.type),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(sensor.name),
                        subtitle: Text('${sensor.type} • ${sensor.location}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${sensor.currentValue} ${sensor.unit}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: sensor.status == 'Online' ? Colors.green : Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                sensor.status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          // Navigate to sensor management
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SensorManagementPage(),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getSensorColor(String type) {
    switch (type.toLowerCase()) {
      case 'temperature':
        return Colors.red;
      case 'humidity':
        return Colors.blue;
      case 'soil_moisture':
        return Colors.brown;
      case 'ph':
        return Colors.purple;
      case 'npk':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  IconData _getSensorIcon(String type) {
    switch (type.toLowerCase()) {
      case 'temperature':
        return Icons.thermostat;
      case 'humidity':
        return Icons.water_drop;
      case 'soil_moisture':
        return Icons.grass;
      case 'ph':
        return Icons.science;
      case 'npk':
        return Icons.eco;
      default:
        return Icons.sensors;
    }
  }

  @override
  void dispose() {
    _bleService.dispose();
    super.dispose();
  }
}
