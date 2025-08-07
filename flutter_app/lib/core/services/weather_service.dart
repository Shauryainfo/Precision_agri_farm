import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/weather.dart';

class WeatherService {
  static final WeatherService _instance = WeatherService._internal();
  factory WeatherService() => _instance;
  WeatherService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void initialize() {
    // Initialize the weather service
    print('WeatherService initialized');
  }

  // OpenWeatherMap API configuration
  // Get your API key from: https://openweathermap.org/api
  static const String _apiKey = '426fe1dcbbc04d60da7bc95cdeaf1b4f';
  static const String _baseUrl = 'https://api.openweathermap.org/data/2.5';
  
  // Default location (Delhi, India) - in real app, get from user's location
  static const double _defaultLat = 28.6139;
  static const double _defaultLng = 77.2090;

  // Get current weather from OpenWeatherMap API
  Future<Weather> getCurrentWeather({String? location, double? lat, double? lng}) async {
    try {
      final latitude = lat ?? _defaultLat;
      final longitude = lng ?? _defaultLng;
      
      final url = '$_baseUrl/weather?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final weather = _parseWeatherData(data);
        
        // Save to Firebase for real-time updates
        await saveWeatherData(weather);
        
        return weather;
      } else {
        print('Weather API error: ${response.statusCode}');
        return _getMockWeatherData();
      }
    } catch (e) {
      print('Error getting weather from API: $e');
      return _getMockWeatherData();
    }
  }

  // Get weather forecast from OpenWeatherMap API
  Future<List<WeatherForecast>> getWeatherForecast({String? location, double? lat, double? lng}) async {
    try {
      final latitude = lat ?? _defaultLat;
      final longitude = lng ?? _defaultLng;
      
      final url = '$_baseUrl/forecast?lat=$latitude&lon=$longitude&appid=$_apiKey&units=metric';
      
      final response = await http.get(Uri.parse(url));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parseForecastData(data);
      } else {
        print('Weather forecast API error: ${response.statusCode}');
        return _getMockForecastData();
      }
    } catch (e) {
      print('Error getting weather forecast from API: $e');
      return _getMockForecastData();
    }
  }

  // Parse weather data from API response
  Weather _parseWeatherData(Map<String, dynamic> data) {
    final main = data['main'] as Map<String, dynamic>;
    final weather = data['weather'][0] as Map<String, dynamic>;
    final wind = data['wind'] as Map<String, dynamic>;
    final clouds = data['clouds'] as Map<String, dynamic>;
    
    return Weather(
      temperature: (main['temp'] as num).toDouble(),
      humidity: (main['humidity'] as num).toDouble(),
      windSpeed: (wind['speed'] as num).toDouble(),
      condition: weather['main'].toString().toLowerCase(),
      description: weather['description'] as String,
      feelsLike: (main['feels_like'] as num).toDouble(),
      pressure: (main['pressure'] as num).toInt(),
      visibility: (data['visibility'] as num?)?.toInt() ?? 10000,
      timestamp: DateTime.fromMillisecondsSinceEpoch((data['dt'] as int) * 1000),
      forecast: [], // Will be populated separately
    );
  }

  // Parse forecast data from API response
  List<WeatherForecast> _parseForecastData(Map<String, dynamic> data) {
    final forecasts = <WeatherForecast>[];
    final list = data['list'] as List<dynamic>;
    
    for (final item in list.take(5)) { // Get next 5 forecasts
      final main = item['main'] as Map<String, dynamic>;
      final weather = item['weather'][0] as Map<String, dynamic>;
      final wind = item['wind'] as Map<String, dynamic>;
      
      forecasts.add(WeatherForecast(
        time: DateTime.fromMillisecondsSinceEpoch((item['dt'] as int) * 1000),
        temperature: (main['temp'] as num).toDouble(),
        condition: weather['main'].toString().toLowerCase(),
        humidity: (main['humidity'] as num).toDouble(),
        windSpeed: (wind['speed'] as num).toDouble(),
      ));
    }
    
    return forecasts;
  }

  // Save weather data to Firestore for real-time updates
  Future<void> saveWeatherData(Weather weather) async {
    try {
      await _firestore.collection('weather').doc('current').set(weather.toMap());
    } catch (e) {
      print('Error saving weather data: $e');
    }
  }

  // Get real-time weather stream
  Stream<Weather> getWeatherStream() {
    return _firestore
        .collection('weather')
        .doc('current')
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return Weather.fromMap(doc.data()!);
      }
      return _getMockWeatherData();
    });
  }

  // Get weather alerts based on current conditions
  Future<List<Map<String, dynamic>>> getWeatherAlerts() async {
    try {
      final weather = await getCurrentWeather();
      final alerts = <Map<String, dynamic>>[];

      // Temperature alerts
      if (weather.temperature > 35) {
        alerts.add({
          'type': 'temperature',
          'message': 'High temperature alert: ${weather.temperature.toStringAsFixed(1)}°C. Monitor crop water requirements.',
          'severity': 'high',
          'timestamp': DateTime.now().toIso8601String(),
        });
      } else if (weather.temperature < 5) {
        alerts.add({
          'type': 'temperature',
          'message': 'Low temperature alert: ${weather.temperature.toStringAsFixed(1)}°C. Protect sensitive crops.',
          'severity': 'high',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      // Humidity alerts
      if (weather.humidity > 85) {
        alerts.add({
          'type': 'humidity',
          'message': 'High humidity alert: ${weather.humidity.toStringAsFixed(1)}%. Monitor for fungal diseases.',
          'severity': 'moderate',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      // Wind alerts
      if (weather.windSpeed > 25) {
        alerts.add({
          'type': 'wind',
          'message': 'High wind alert: ${weather.windSpeed.toStringAsFixed(1)} km/h. Secure equipment.',
          'severity': 'moderate',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      // Rain alerts
      if (weather.condition.contains('rain')) {
        alerts.add({
          'type': 'rain',
          'message': 'Rain expected. Adjust irrigation schedule and delay fertilizer applications.',
          'severity': 'low',
          'timestamp': DateTime.now().toIso8601String(),
        });
      }

      return alerts;
    } catch (e) {
      print('Error getting weather alerts: $e');
      return [];
    }
  }

  // Get weather recommendations for farming
  Future<List<String>> getFarmingRecommendations(Weather weather) async {
    final recommendations = <String>[];

    // Temperature-based recommendations
    if (weather.temperature > 30) {
      recommendations.add('High temperature detected. Increase irrigation frequency and monitor crop stress.');
    } else if (weather.temperature < 10) {
      recommendations.add('Low temperature alert. Protect sensitive crops and delay field operations.');
    }

    // Humidity-based recommendations
    if (weather.humidity > 80) {
      recommendations.add('High humidity detected. Monitor for fungal diseases and apply preventive measures.');
    } else if (weather.humidity < 30) {
      recommendations.add('Low humidity detected. Consider misting systems for sensitive crops.');
    }

    // Wind-based recommendations
    if (weather.windSpeed > 20) {
      recommendations.add('High wind speed. Secure equipment and protect crops from wind damage.');
    }

    // Rain-based recommendations
    if (weather.condition.contains('rain')) {
      recommendations.add('Rain expected. Adjust irrigation schedules and delay fertilizer applications.');
    }

    // UV index recommendations (if available)
    if (weather.condition.contains('clear') && weather.temperature > 25) {
      recommendations.add('High UV conditions. Consider shade protection for sensitive crops.');
    }

    return recommendations;
  }

  // Get weather-based crop recommendations
  Future<List<Map<String, dynamic>>> getWeatherBasedCropRecommendations() async {
    try {
      final weather = await getCurrentWeather();
      final recommendations = <Map<String, dynamic>>[];

      // Temperature-based crop suggestions
      if (weather.temperature >= 20 && weather.temperature <= 30) {
        recommendations.add({
          'crop': 'Wheat',
          'reason': 'Optimal temperature range for wheat cultivation',
          'confidence': 0.85,
        });
      }

      if (weather.temperature >= 25 && weather.temperature <= 35) {
        recommendations.add({
          'crop': 'Rice',
          'reason': 'Suitable temperature for rice cultivation',
          'confidence': 0.80,
        });
      }

      if (weather.temperature >= 20 && weather.temperature <= 35) {
        recommendations.add({
          'crop': 'Cotton',
          'reason': 'Good temperature range for cotton cultivation',
          'confidence': 0.75,
        });
      }

      // Humidity-based adjustments
      if (weather.humidity > 70) {
        recommendations.add({
          'crop': 'Rice',
          'reason': 'High humidity favors rice cultivation',
          'confidence': 0.90,
        });
      }

      return recommendations;
    } catch (e) {
      print('Error getting weather-based crop recommendations: $e');
      return [];
    }
  }

  // Mock weather data for demo (fallback)
  Weather _getMockWeatherData() {
    final now = DateTime.now();
    final hour = now.hour;
    
    // Simulate different weather based on time of day
    double temperature;
    String condition;
    
    if (hour >= 6 && hour < 12) {
      temperature = 25.0 + (hour - 6) * 2; // Morning warming
      condition = 'sunny';
    } else if (hour >= 12 && hour < 18) {
      temperature = 32.0 - (hour - 12) * 1.5; // Afternoon cooling
      condition = hour >= 15 ? 'cloudy' : 'sunny';
    } else if (hour >= 18 && hour < 22) {
      temperature = 28.0 - (hour - 18) * 2; // Evening cooling
      condition = 'cloudy';
    } else {
      temperature = 22.0; // Night
      condition = 'clear';
    }

    return Weather(
      temperature: temperature,
      humidity: 65.0 + (DateTime.now().minute % 20),
      windSpeed: 12.0 + (DateTime.now().minute % 8),
      condition: condition,
      description: _getWeatherDescription(condition),
      feelsLike: temperature + 2.0,
      pressure: 1013,
      visibility: 10000,
      timestamp: now,
      forecast: _getMockForecastData(),
    );
  }

  List<WeatherForecast> _getMockForecastData() {
    final now = DateTime.now();
    final forecasts = <WeatherForecast>[];
    
    for (int i = 0; i < 5; i++) {
      final time = now.add(Duration(hours: i * 3));
      final hour = time.hour;
      
      double temperature;
      String condition;
      
      if (hour >= 6 && hour < 12) {
        temperature = 25.0 + (hour - 6) * 2;
        condition = 'sunny';
      } else if (hour >= 12 && hour < 18) {
        temperature = 32.0 - (hour - 12) * 1.5;
        condition = hour >= 15 ? 'cloudy' : 'sunny';
      } else if (hour >= 18 && hour < 22) {
        temperature = 28.0 - (hour - 18) * 2;
        condition = 'cloudy';
      } else {
        temperature = 22.0;
        condition = 'clear';
      }

      forecasts.add(WeatherForecast(
        time: time,
        temperature: temperature,
        condition: condition,
        humidity: 65.0 + (i * 5),
        windSpeed: 12.0 + (i * 2),
      ));
    }
    
    return forecasts;
  }

  String _getWeatherDescription(String condition) {
    switch (condition) {
      case 'sunny':
        return 'Clear sky with bright sunshine';
      case 'cloudy':
        return 'Partly cloudy with scattered clouds';
      case 'rainy':
        return 'Light rain showers expected';
      case 'clear':
        return 'Clear night sky';
      case 'thunderstorm':
        return 'Thunderstorm conditions';
      case 'drizzle':
        return 'Light drizzle';
      case 'fog':
        return 'Foggy conditions';
      case 'mist':
        return 'Misty conditions';
      default:
        return 'Fair weather conditions';
    }
  }

  // Start weather simulation for real-time updates (for demo purposes)
  void startWeatherSimulation() {
    // Update weather every 5 minutes
    Future.delayed(const Duration(minutes: 5), () {
      _updateWeatherData();
    });
  }

  void _updateWeatherData() {
    final weather = _getMockWeatherData();
    saveWeatherData(weather);
    
    // Schedule next update
    Future.delayed(const Duration(minutes: 5), () {
      _updateWeatherData();
    });
  }

  // Get weather statistics for analytics
  Future<Map<String, dynamic>> getWeatherStatistics({int days = 7}) async {
    try {
      final now = DateTime.now();
      final startDate = now.subtract(Duration(days: days));
      
      // In a real app, you would query historical weather data
      // For now, return mock statistics
      return {
        'averageTemperature': 28.5,
        'averageHumidity': 65.2,
        'averageWindSpeed': 12.8,
        'rainyDays': 2,
        'sunnyDays': 4,
        'cloudyDays': 1,
        'temperatureRange': {
          'min': 22.0,
          'max': 35.0,
        },
        'mostCommonCondition': 'sunny',
      };
    } catch (e) {
      print('Error getting weather statistics: $e');
      return {};
    }
  }

  // Get weather forecast for specific date range
  Future<List<WeatherForecast>> getWeatherForecastForRange({
    required DateTime startDate,
    required DateTime endDate,
    double? lat,
    double? lng,
  }) async {
    try {
      // In a real app, you would call the API for specific date range
      // For now, return mock data
      final forecasts = <WeatherForecast>[];
      final days = endDate.difference(startDate).inDays;
      
      for (int i = 0; i < days; i++) {
        final date = startDate.add(Duration(days: i));
        forecasts.add(WeatherForecast(
          time: date,
          temperature: 25.0 + (i % 5),
          condition: i % 3 == 0 ? 'sunny' : 'cloudy',
          humidity: 60.0 + (i % 20),
          windSpeed: 10.0 + (i % 5),
        ));
      }
      
      return forecasts;
    } catch (e) {
      print('Error getting weather forecast for range: $e');
      return [];
    }
  }
}
