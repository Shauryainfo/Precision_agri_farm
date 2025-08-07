import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/providers/dashboard_provider.dart';
import '../../../../generated/app_localizations.dart';

class WeatherWidget extends StatelessWidget {
  final dynamic weather;
  
  const WeatherWidget({
    super.key,
    this.weather,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, dashboardProvider, child) {
        final currentWeather = weather ?? dashboardProvider.weather;
        
        if (currentWeather == null) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.weather,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          AppLocalizations.of(context)!.farmLocation,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Current Weather
                Row(
                  children: [
                    // Weather Icon
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Icon(
                        _getWeatherIcon(_getWeatherCondition(currentWeather)),
                        size: 32,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Temperature and Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${_getTemperature(currentWeather).toStringAsFixed(1)}°C',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _getWeatherCondition(currentWeather).toUpperCase(),
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${AppLocalizations.of(context)!.feelsLike} ${_getFeelsLike(currentWeather).toStringAsFixed(1)}°C',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Humidity and Wind
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.water_drop,
                              size: 16,
                              color: AppTheme.primaryCyan,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_getHumidity(currentWeather).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.air,
                              size: 16,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${_getWindSpeed(currentWeather).toStringAsFixed(1)} km/h',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Weather Description
                Text(
                  _getWeatherDescription(currentWeather),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper methods to safely extract weather data
  double _getTemperature(dynamic weather) {
    if (weather is Map) {
      return (weather['temperature'] ?? 25.0).toDouble();
    }
    return weather?.temperature?.toDouble() ?? 25.0;
  }

  double _getFeelsLike(dynamic weather) {
    if (weather is Map) {
      return (weather['feelsLike'] ?? 25.0).toDouble();
    }
    return weather?.feelsLike?.toDouble() ?? 25.0;
  }

  double _getHumidity(dynamic weather) {
    if (weather is Map) {
      return (weather['humidity'] ?? 65.0).toDouble();
    }
    return weather?.humidity?.toDouble() ?? 65.0;
  }

  double _getWindSpeed(dynamic weather) {
    if (weather is Map) {
      return (weather['windSpeed'] ?? 12.0).toDouble();
    }
    return weather?.windSpeed?.toDouble() ?? 12.0;
  }

  String _getWeatherCondition(dynamic weather) {
    if (weather is Map) {
      return weather['condition'] ?? 'sunny';
    }
    return weather?.condition ?? 'sunny';
  }

  String _getWeatherDescription(dynamic weather) {
    if (weather is Map) {
      return weather['description'] ?? 'Fair weather conditions';
    }
    return weather?.description ?? 'Fair weather conditions';
  }

  IconData _getWeatherIcon(String condition) {
    switch (condition.toLowerCase()) {
      case 'sunny':
        return Icons.wb_sunny;
      case 'cloudy':
        return Icons.cloud;
      case 'rainy':
        return Icons.grain;
      case 'clear':
        return Icons.nightlight_round;
      default:
        return Icons.wb_sunny;
    }
  }
} 