class Weather {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final String condition; // sunny, cloudy, rainy, etc.
  final String description;
  final double feelsLike;
  final int pressure;
  final int visibility;
  final DateTime timestamp;
  final List<WeatherForecast> forecast;

  Weather({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.condition,
    required this.description,
    required this.feelsLike,
    required this.pressure,
    required this.visibility,
    required this.timestamp,
    required this.forecast,
  });

  factory Weather.fromMap(Map<String, dynamic> map) {
    return Weather(
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      humidity: (map['humidity'] ?? 0.0).toDouble(),
      windSpeed: (map['windSpeed'] ?? 0.0).toDouble(),
      condition: map['condition'] ?? 'sunny',
      description: map['description'] ?? '',
      feelsLike: (map['feelsLike'] ?? 0.0).toDouble(),
      pressure: map['pressure'] ?? 1013,
      visibility: map['visibility'] ?? 10000,
      timestamp: map['timestamp'] != null 
          ? DateTime.parse(map['timestamp']) 
          : DateTime.now(),
      forecast: (map['forecast'] as List<dynamic>?)
          ?.map((e) => WeatherForecast.fromMap(e))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'condition': condition,
      'description': description,
      'feelsLike': feelsLike,
      'pressure': pressure,
      'visibility': visibility,
      'timestamp': timestamp.toIso8601String(),
      'forecast': forecast.map((e) => e.toMap()).toList(),
    };
  }
}

class WeatherForecast {
  final DateTime time;
  final double temperature;
  final String condition;
  final double humidity;
  final double windSpeed;

  WeatherForecast({
    required this.time,
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
  });

  factory WeatherForecast.fromMap(Map<String, dynamic> map) {
    return WeatherForecast(
      time: map['time'] != null 
          ? DateTime.parse(map['time']) 
          : DateTime.now(),
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      condition: map['condition'] ?? 'sunny',
      humidity: (map['humidity'] ?? 0.0).toDouble(),
      windSpeed: (map['windSpeed'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time.toIso8601String(),
      'temperature': temperature,
      'condition': condition,
      'humidity': humidity,
      'windSpeed': windSpeed,
    };
  }
} 