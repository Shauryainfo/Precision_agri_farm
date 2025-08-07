import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/theme_provider.dart';
import 'package:intl/intl.dart';

class WeatherMonitoringPage extends StatefulWidget {
  const WeatherMonitoringPage({super.key});

  @override
  State<WeatherMonitoringPage> createState() => _WeatherMonitoringPageState();
}

class _WeatherMonitoringPageState extends State<WeatherMonitoringPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  String _selectedLocation = 'Main Field';
  String _selectedTimeframe = 'Today';
  bool _isLoading = true;
  
  // Mock weather data - in real app, this would come from weather APIs
  final Map<String, dynamic> _currentWeather = {
    'temperature': 24.5,
    'humidity': 65,
    'rainfall': 0.0,
    'windSpeed': 12.3,
    'windDirection': 'NE',
    'uvIndex': 6,
    'pressure': 1013.2,
    'condition': 'Partly Cloudy',
    'icon': 'partly_cloudy',
  };

  final List<Map<String, dynamic>> _forecast = [
    {
      'date': DateTime.now().add(const Duration(days: 1)),
      'high': 26.0,
      'low': 18.0,
      'condition': 'Sunny',
      'rainfall': 0.0,
      'humidity': 60,
    },
    {
      'date': DateTime.now().add(const Duration(days: 2)),
      'high': 28.0,
      'low': 20.0,
      'condition': 'Clear',
      'rainfall': 0.0,
      'humidity': 55,
    },
    {
      'date': DateTime.now().add(const Duration(days: 3)),
      'high': 22.0,
      'low': 15.0,
      'condition': 'Rainy',
      'rainfall': 15.2,
      'humidity': 85,
    },
    {
      'date': DateTime.now().add(const Duration(days: 4)),
      'high': 25.0,
      'low': 17.0,
      'condition': 'Cloudy',
      'rainfall': 5.0,
      'humidity': 70,
    },
    {
      'date': DateTime.now().add(const Duration(days: 5)),
      'high': 27.0,
      'low': 19.0,
      'condition': 'Partly Cloudy',
      'rainfall': 0.0,
      'humidity': 65,
    },
    {
      'date': DateTime.now().add(const Duration(days: 6)),
      'high': 29.0,
      'low': 21.0,
      'condition': 'Sunny',
      'rainfall': 0.0,
      'humidity': 50,
    },
    {
      'date': DateTime.now().add(const Duration(days: 7)),
      'high': 30.0,
      'low': 22.0,
      'condition': 'Clear',
      'rainfall': 0.0,
      'humidity': 45,
    },
  ];

  final List<Map<String, dynamic>> _alerts = [
    {
      'type': 'frost_warning',
      'title': 'Frost Warning',
      'message': 'Temperatures expected to drop below 2°C tonight',
      'severity': 'high',
      'time': DateTime.now().add(const Duration(hours: 6)),
    },
    {
      'type': 'heavy_rain',
      'title': 'Heavy Rain Alert',
      'message': 'Heavy rainfall expected in 48 hours',
      'severity': 'medium',
      'time': DateTime.now().add(const Duration(days: 2)),
    },
    {
      'type': 'optimal_planting',
      'title': 'Optimal Planting Window',
      'message': 'Perfect conditions for planting corn in 3 days',
      'severity': 'low',
      'time': DateTime.now().add(const Duration(days: 3)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadWeatherData();
  }

  Future<void> _loadWeatherData() async {
    // Simulate loading weather data
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkModeActive(context);
    
    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF121212) : Colors.grey[50],
      appBar: AppBar(
        title: const Text('Weather Monitoring'),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadWeatherData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLocationSelector(isDarkMode),
                  const SizedBox(height: 16),
                  _buildCurrentWeatherCard(isDarkMode),
                  const SizedBox(height: 16),
                  _buildWeatherForecastCard(isDarkMode),
                  const SizedBox(height: 16),
                  _buildAgriculturalAlertsCard(isDarkMode),
                  const SizedBox(height: 16),
                  _buildWeatherDataCard(isDarkMode),
                  const SizedBox(height: 16),
                  _buildHistoricalDataCard(isDarkMode),
                  const SizedBox(height: 16),
                  _buildMicroclimateCard(isDarkMode),
                ],
              ),
            ),
    );
  }

  Widget _buildLocationSelector(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.location_on,
              color: const Color(0xFF2E7D32),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButton<String>(
                value: _selectedLocation,
                isExpanded: true,
                underline: Container(),
                items: [
                  'Main Field',
                  'North Field',
                  'South Field',
                  'East Field',
                  'West Field',
                ].map((location) => DropdownMenuItem(
                  value: location,
                  child: Text(location),
                )).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedLocation = value!;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentWeatherCard(bool isDarkMode) {
    return Card(
      elevation: isDarkMode ? 4 : 2,
      color: isDarkMode ? const Color(0xFF1E1E1E) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.wb_sunny,
                  color: Colors.orange,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Weather',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDarkMode ? Colors.white : Colors.black87,
                        ),
                      ),
                      Text(
                        _currentWeather['condition'],
                        style: TextStyle(
                          fontSize: 14,
                          color: isDarkMode ? Colors.white70 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${_currentWeather['temperature'].toStringAsFixed(1)}°C',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildWeatherDataGrid(isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherDataGrid(bool isDarkMode) {
    final data = [
      {'icon': Icons.thermostat, 'label': 'Humidity', 'value': '${_currentWeather['humidity']}%'},
      {'icon': Icons.water_drop, 'label': 'Rainfall', 'value': '${_currentWeather['rainfall']}mm'},
      {'icon': Icons.air, 'label': 'Wind', 'value': '${_currentWeather['windSpeed']} km/h ${_currentWeather['windDirection']}'},
      {'icon': Icons.wb_sunny, 'label': 'UV Index', 'value': '${_currentWeather['uvIndex']}'},
      {'icon': Icons.speed, 'label': 'Pressure', 'value': '${_currentWeather['pressure']} hPa'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 5,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: data.length,
      itemBuilder: (context, index) {
        final item = data[index];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            children: [
              Icon(
                item['icon'] as IconData,
                color: const Color(0xFF2E7D32),
                size: 16,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item['label'] as String,
                      style: TextStyle(
                        fontSize: 10,
                        color: isDarkMode ? Colors.white70 : Colors.grey[600],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item['value'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeatherForecastCard(bool isDarkMode) {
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
                  Icons.calendar_today,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  '7-Day Forecast',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
                         SizedBox(
               height: 100,
               child: ListView.builder(
                 scrollDirection: Axis.horizontal,
                 itemCount: _forecast.length,
                 itemBuilder: (context, index) {
                   final day = _forecast[index];
                   return Container(
                     width: 80,
                     margin: const EdgeInsets.only(right: 8),
                     padding: const EdgeInsets.all(6),
                     decoration: BoxDecoration(
                       color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
                       borderRadius: BorderRadius.circular(8),
                     ),
                     child: Column(
                       mainAxisAlignment: MainAxisAlignment.center,
                       mainAxisSize: MainAxisSize.min,
                       children: [
                         Text(
                           DateFormat('E').format(day['date'] as DateTime),
                           style: TextStyle(
                             fontSize: 10,
                             fontWeight: FontWeight.w600,
                             color: isDarkMode ? Colors.white : Colors.black87,
                           ),
                           overflow: TextOverflow.ellipsis,
                         ),
                         const SizedBox(height: 4),
                         Icon(
                           _getWeatherIcon(day['condition'] as String),
                           color: const Color(0xFF2E7D32),
                           size: 18,
                         ),
                         const SizedBox(height: 4),
                         Text(
                           '${day['high'].toStringAsFixed(0)}°',
                           style: TextStyle(
                             fontSize: 12,
                             fontWeight: FontWeight.bold,
                             color: isDarkMode ? Colors.white : Colors.black87,
                           ),
                         ),
                         Text(
                           '${day['low'].toStringAsFixed(0)}°',
                           style: TextStyle(
                             fontSize: 10,
                             color: isDarkMode ? Colors.white70 : Colors.grey[600],
                           ),
                         ),
                         if (day['rainfall'] > 0)
                           Text(
                             '${day['rainfall'].toStringAsFixed(1)}mm',
                             style: TextStyle(
                               fontSize: 8,
                               color: Colors.blue,
                             ),
                           ),
                       ],
                     ),
                   );
                 },
               ),
             ),
          ],
        ),
      ),
    );
  }

  Widget _buildAgriculturalAlertsCard(bool isDarkMode) {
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
                  Icons.warning,
                  color: Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Agricultural Alerts',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ..._alerts.map((alert) => _buildAlertItem(alert, isDarkMode)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertItem(Map<String, dynamic> alert, bool isDarkMode) {
    Color severityColor;
    IconData severityIcon;
    
    switch (alert['severity']) {
      case 'high':
        severityColor = Colors.red;
        severityIcon = Icons.error;
        break;
      case 'medium':
        severityColor = Colors.orange;
        severityIcon = Icons.warning;
        break;
      case 'low':
        severityColor = Colors.green;
        severityIcon = Icons.info;
        break;
      default:
        severityColor = Colors.grey;
        severityIcon = Icons.info;
    }

         return Container(
       margin: const EdgeInsets.only(bottom: 8),
       padding: const EdgeInsets.all(8),
       decoration: BoxDecoration(
         color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
         borderRadius: BorderRadius.circular(8),
         border: Border(
           left: BorderSide(
             width: 4,
             color: severityColor,
           ),
         ),
       ),
       child: Row(
         children: [
           Icon(
             severityIcon,
             color: severityColor,
             size: 16,
           ),
           const SizedBox(width: 8),
           Expanded(
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               mainAxisSize: MainAxisSize.min,
               children: [
                 Text(
                   alert['title'] as String,
                   style: TextStyle(
                     fontSize: 12,
                     fontWeight: FontWeight.w600,
                     color: isDarkMode ? Colors.white : Colors.black87,
                   ),
                   overflow: TextOverflow.ellipsis,
                 ),
                 const SizedBox(height: 2),
                 Text(
                   alert['message'] as String,
                   style: TextStyle(
                     fontSize: 10,
                     color: isDarkMode ? Colors.white70 : Colors.grey[600],
                   ),
                   overflow: TextOverflow.ellipsis,
                   maxLines: 2,
                 ),
                 const SizedBox(height: 2),
                 Text(
                   'In ${_getTimeUntil(alert['time'] as DateTime)}',
                   style: TextStyle(
                     fontSize: 8,
                     color: severityColor,
                     fontWeight: FontWeight.w500,
                   ),
                 ),
               ],
             ),
           ),
         ],
       ),
     );
  }

  Widget _buildWeatherDataCard(bool isDarkMode) {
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
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  'Weather Data Points',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildDataPoint('Temperature', '${_currentWeather['temperature']}°C', Icons.thermostat, isDarkMode),
            _buildDataPoint('Humidity', '${_currentWeather['humidity']}%', Icons.water_drop, isDarkMode),
            _buildDataPoint('Rainfall', '${_currentWeather['rainfall']}mm', Icons.umbrella, isDarkMode),
            _buildDataPoint('Wind Speed', '${_currentWeather['windSpeed']} km/h', Icons.air, isDarkMode),
            _buildDataPoint('Wind Direction', _currentWeather['windDirection'], Icons.compass_calibration, isDarkMode),
            _buildDataPoint('UV Index', '${_currentWeather['uvIndex']}', Icons.wb_sunny, isDarkMode),
            _buildDataPoint('Pressure', '${_currentWeather['pressure']} hPa', Icons.speed, isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildDataPoint(String label, String value, IconData icon, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF2E7D32),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoricalDataCard(bool isDarkMode) {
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
                  Icons.history,
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  'Historical Data',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButton<String>(
                    value: _selectedTimeframe,
                    isExpanded: true,
                    underline: Container(),
                    items: [
                      'Today',
                      'This Week',
                      'This Month',
                      'This Year',
                    ].map((timeframe) => DropdownMenuItem(
                      value: timeframe,
                      child: Text(timeframe),
                    )).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedTimeframe = value!;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    // Show historical data chart
                  },
                  icon: const Icon(Icons.show_chart),
                  label: const Text('View Chart'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF2A2A2A) : Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.show_chart,
                      size: 48,
                      color: isDarkMode ? Colors.white70 : Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Weather Pattern Analysis',
                      style: TextStyle(
                        fontSize: 16,
                        color: isDarkMode ? Colors.white70 : Colors.grey[600],
                      ),
                    ),
                    Text(
                      'Historical data for $_selectedTimeframe',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDarkMode ? Colors.white54 : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMicroclimateCard(bool isDarkMode) {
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
                  color: const Color(0xFF2E7D32),
                ),
                const SizedBox(width: 8),
                Text(
                  'Microclimate Monitoring',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDarkMode ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildMicroclimateData('Soil Temperature', '22.5°C', Icons.thermostat, isDarkMode),
            _buildMicroclimateData('Soil Moisture', '45%', Icons.water_drop, isDarkMode),
            _buildMicroclimateData('Air Temperature', '24.5°C', Icons.air, isDarkMode),
            _buildMicroclimateData('Relative Humidity', '65%', Icons.opacity, isDarkMode),
            _buildMicroclimateData('Solar Radiation', '850 W/m²', Icons.wb_sunny, isDarkMode),
            _buildMicroclimateData('Leaf Wetness', '0%', Icons.eco, isDarkMode),
          ],
        ),
      ),
    );
  }

  Widget _buildMicroclimateData(String label, String value, IconData icon, bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF2E7D32),
            size: 16,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDarkMode ? Colors.white70 : Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
      case 'clear':
        return Icons.wb_sunny;
      case 'cloudy':
        return Icons.cloud;
      case 'partly cloudy':
        return Icons.cloud_queue;
      case 'rainy':
      case 'rain':
        return Icons.grain;
      case 'stormy':
        return Icons.thunderstorm;
      case 'snowy':
        return Icons.ac_unit;
      default:
        return Icons.wb_sunny;
    }
  }

  String _getTimeUntil(DateTime time) {
    final now = DateTime.now();
    final difference = time.difference(now);
    
    if (difference.inDays > 0) {
      return '${difference.inDays} days';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hours';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minutes';
    } else {
      return 'now';
    }
  }
} 