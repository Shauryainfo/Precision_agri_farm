# AI Insights System - Precision Agri Farm

## Overview

The AI Insights system provides real-time farming recommendations based on field data, weather conditions, sensor readings, and historical patterns. It integrates with Firebase for real-time data updates and OpenWeatherMap API for live weather information.

## Features

### 🧠 Real-Time AI Recommendations
- **Field Analysis**: Analyzes soil moisture, pH, nutrient levels, and crop health
- **Weather Integration**: Considers current weather conditions and forecasts
- **Sensor Data**: Processes IoT sensor readings for precise recommendations
- **Crop-Specific Advice**: Tailored recommendations for different crop types and growth stages

### 🌤️ Weather Integration
- **Live Weather Data**: Real-time weather from OpenWeatherMap API
- **Weather Alerts**: Automatic alerts for extreme weather conditions
- **Forecast Analysis**: Weather-based farming recommendations
- **Location-Based**: Supports multiple field locations

### 📊 Smart Analytics
- **Historical Insights**: Performance tracking and trend analysis
- **Confidence Scoring**: AI confidence levels for each recommendation
- **Priority System**: Urgent, high, medium, and low priority alerts
- **Success Tracking**: Monitor recommendation effectiveness

## Architecture

### Core Services

#### 1. AI Service (`lib/core/services/ai_service.dart`)
```dart
class AIService {
  // Real-time recommendations based on field data
  Future<List<Map<String, dynamic>>> getRealTimeRecommendations({
    String? fieldId,
    String? userId,
  });
  
  // Real-time recommendations stream
  Stream<List<Map<String, dynamic>>> getRecommendationsStream({String? userId});
  
  // Crop suggestions based on conditions
  Future<List<Map<String, dynamic>>> getCropSuggestions({
    required double soilPh,
    required double soilMoisture,
    required String soilType,
    required Weather weather,
  });
}
```

#### 2. Weather Service (`lib/core/services/weather_service.dart`)
```dart
class WeatherService {
  // Current weather from OpenWeatherMap API
  Future<Weather> getCurrentWeather({double? lat, double? lng});
  
  // Weather forecast
  Future<List<WeatherForecast>> getWeatherForecast({double? lat, double? lng});
  
  // Real-time weather stream
  Stream<Weather> getWeatherStream();
  
  // Weather-based farming recommendations
  Future<List<String>> getFarmingRecommendations(Weather weather);
}
```

### Data Models

#### Weather Model (`lib/core/models/weather.dart`)
```dart
class Weather {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final String condition;
  final String description;
  final double feelsLike;
  final int pressure;
  final int visibility;
  final DateTime timestamp;
  final List<WeatherForecast> forecast;
}
```

#### Field Model (`lib/core/models/field_model.dart`)
```dart
class Field {
  final String id;
  final String name;
  final String location;
  final double area;
  final String cropType;
  final String status;
  final double soilMoisture;
  final double soilPh;
  final bool pestAlert;
  final bool diseaseAlert;
}
```

## Setup Instructions

### 1. API Keys Configuration

#### OpenWeatherMap API
1. Sign up at [OpenWeatherMap](https://openweathermap.org/api)
2. Get your API key
3. Update the API key in `lib/core/services/weather_service.dart`:
```dart
static const String _apiKey = 'your_openweathermap_api_key_here';
```

#### OpenAI API (Optional - for advanced AI)
1. Sign up at [OpenAI](https://platform.openai.com/)
2. Get your API key
3. Update the API key in `lib/core/services/ai_service.dart`:
```dart
static const String _openaiApiKey = 'your_openai_api_key_here';
```

### 2. Firebase Configuration

#### Firestore Collections
The system uses the following Firestore collections:

```javascript
// Fields collection
fields: {
  fieldId: {
    id: string,
    name: string,
    location: string,
    area: number,
    cropType: string,
    status: string,
    soilMoisture: number,
    soilPh: number,
    pestAlert: boolean,
    diseaseAlert: boolean,
    userId: string,
    createdAt: timestamp,
    updatedAt: timestamp
  }
}

// Sensors collection
sensors: {
  sensorId: {
    fieldId: string,
    type: string, // 'soil_ph', 'nitrogen', 'phosphorus', 'potassium'
    value: number,
    timestamp: timestamp
  }
}

// Weather collection
weather: {
  current: {
    temperature: number,
    humidity: number,
    windSpeed: number,
    condition: string,
    timestamp: timestamp
  }
}

// AI Recommendations collection
ai_recommendations: {
  recommendationId: {
    type: string, // 'irrigation', 'fertilizer', 'pest_control', etc.
    title: string,
    message: string,
    confidence: number,
    priority: string, // 'urgent', 'high', 'medium', 'low'
    category: string,
    action: string,
    fieldId: string,
    fieldName: string,
    userId: string,
    timestamp: timestamp,
    createdAt: timestamp
  }
}
```

### 3. Dependencies

Add these dependencies to `pubspec.yaml`:
```yaml
dependencies:
  flutter:
    sdk: flutter
  cloud_firestore: ^4.15.5
  firebase_auth: ^4.17.4
  http: ^1.1.2
  provider: ^6.1.1
  intl: ^0.19.0
```

## Usage Examples

### 1. Get Real-Time AI Recommendations

```dart
final aiService = AIService();

// Get recommendations for all fields
final recommendations = await aiService.getRealTimeRecommendations(
  userId: 'user123',
);

// Get recommendations for specific field
final fieldRecommendations = await aiService.getRealTimeRecommendations(
  fieldId: 'field456',
  userId: 'user123',
);

// Listen to real-time updates
aiService.getRecommendationsStream(userId: 'user123').listen(
  (recommendations) {
    print('New recommendations: ${recommendations.length}');
  },
);
```

### 2. Get Weather Data

```dart
final weatherService = WeatherService();

// Get current weather
final weather = await weatherService.getCurrentWeather(
  lat: 28.6139,
  lng: 77.2090,
);

// Get weather forecast
final forecast = await weatherService.getWeatherForecast(
  lat: 28.6139,
  lng: 77.2090,
);

// Listen to weather updates
weatherService.getWeatherStream().listen(
  (weather) {
    print('Current temperature: ${weather.temperature}°C');
  },
);
```

### 3. Get Crop Suggestions

```dart
final aiService = AIService();
final weatherService = WeatherService();

final weather = await weatherService.getCurrentWeather();

final suggestions = await aiService.getCropSuggestions(
  soilPh: 6.8,
  soilMoisture: 75.0,
  soilType: 'Loamy',
  weather: weather,
);
```

## Recommendation Types

### 1. Irrigation Recommendations
- **Low Soil Moisture Alert**: When soil moisture < 40%
- **Irrigation Schedule**: When soil moisture < 60%
- **Weather-Based**: Adjust irrigation based on rain forecast

### 2. Fertilizer Recommendations
- **Nitrogen Deficiency**: When N levels < 200 kg/ha
- **Phosphorus Deficiency**: When P levels < 15 ppm
- **Potassium Deficiency**: When K levels < 150 kg/ha
- **Crop-Specific**: Based on growth stage and crop type

### 3. Pest & Disease Management
- **Pest Alert**: When pest infestation detected
- **Disease Alert**: When disease symptoms detected
- **Preventive Measures**: Based on weather conditions

### 4. Weather Alerts
- **High Temperature**: When > 35°C
- **Low Temperature**: When < 5°C
- **High Humidity**: When > 85%
- **High Wind**: When > 25 km/h
- **Rain Expected**: Adjust operations accordingly

## AI Analysis Logic

### Field Analysis
```dart
Future<List<Map<String, dynamic>>> _analyzeField({
  required Map<String, dynamic> field,
  required Map<String, dynamic> weather,
  required List<Map<String, dynamic>> sensors,
}) async {
  // Soil moisture analysis
  if (soilMoisture < 40) {
    // Generate urgent irrigation alert
  }
  
  // Crop growth stage analysis
  if (daysSincePlanting >= 30 && cropType == 'wheat') {
    // Generate fertilizer recommendation
  }
  
  // Pest and disease monitoring
  if (pestAlert) {
    // Generate pest control recommendation
  }
}
```

### Weather Analysis
```dart
Future<List<Map<String, dynamic>>> _analyzeWeather(
  Map<String, dynamic> weather,
  List<Map<String, dynamic>> fields,
) async {
  // Temperature-based recommendations
  if (temperature > 35) {
    // Generate high temperature alert
  }
  
  // Humidity-based recommendations
  if (humidity > 85) {
    // Generate disease prevention alert
  }
  
  // Wind-based recommendations
  if (windSpeed > 25) {
    // Generate equipment security alert
  }
}
```

### Sensor Analysis
```dart
Future<List<Map<String, dynamic>>> _analyzeSensors(
  List<Map<String, dynamic>> sensors,
  List<Map<String, dynamic>> fields,
) async {
  for (final sensor in sensors) {
    switch (sensor['type']) {
      case 'soil_ph':
        if (value < 5.5) {
          // Generate lime application recommendation
        }
        break;
      case 'nitrogen':
        if (value < 200) {
          // Generate nitrogen fertilizer recommendation
        }
        break;
    }
  }
}
```

## Performance Optimization

### 1. Caching
- Weather data cached for 5 minutes
- Field data cached for 10 minutes
- Sensor data cached for 2 minutes

### 2. Batch Operations
- Multiple recommendations saved in batch
- Sensor data updates batched
- Weather data updates optimized

### 3. Real-Time Updates
- Firestore streams for live updates
- WebSocket-like behavior for instant notifications
- Efficient data synchronization

## Error Handling

### 1. API Failures
```dart
try {
  final weather = await weatherService.getCurrentWeather();
} catch (e) {
  // Fallback to mock data
  final weather = weatherService._getMockWeatherData();
}
```

### 2. Network Issues
- Automatic retry with exponential backoff
- Offline mode with cached data
- Graceful degradation

### 3. Data Validation
- Input validation for all API calls
- Data sanitization before processing
- Fallback values for missing data

## Testing

### 1. Unit Tests
```dart
test('AI Service generates recommendations', () async {
  final aiService = AIService();
  final recommendations = await aiService.getRealTimeRecommendations();
  expect(recommendations, isNotEmpty);
});
```

### 2. Integration Tests
```dart
testWidgets('AI Recommendations page loads', (tester) async {
  await tester.pumpWidget(MaterialApp(home: AIRecommendationsPage()));
  expect(find.text('AI Recommendations'), findsOneWidget);
});
```

### 3. Mock Data
- Comprehensive mock data for testing
- Simulated API responses
- Test scenarios for all recommendation types

## Deployment

### 1. Production Setup
1. Configure production Firebase project
2. Set up OpenWeatherMap API key
3. Configure proper security rules
4. Set up monitoring and logging

### 2. Environment Variables
```bash
# .env file
OPENWEATHERMAP_API_KEY=your_api_key_here
OPENAI_API_KEY=your_api_key_here
FIREBASE_PROJECT_ID=your_project_id
```

### 3. Security Rules
```javascript
// Firestore security rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /ai_recommendations/{docId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
  }
}
```

## Monitoring & Analytics

### 1. Performance Metrics
- Recommendation generation time
- API response times
- User engagement metrics
- Recommendation success rates

### 2. Error Tracking
- API failure rates
- Data validation errors
- User feedback integration

### 3. Usage Analytics
- Most common recommendations
- User interaction patterns
- Feature adoption rates

## Future Enhancements

### 1. Advanced AI Integration
- OpenAI GPT-4 for natural language recommendations
- Machine learning models for yield prediction
- Computer vision for crop disease detection

### 2. IoT Integration
- Real-time sensor data processing
- Automated irrigation control
- Drone imagery analysis

### 3. Market Integration
- Crop price predictions
- Market demand analysis
- Supply chain optimization

### 4. Mobile Features
- Push notifications for urgent alerts
- Offline mode with sync
- GPS-based field mapping

## Support & Documentation

For additional support:
- Check the Firebase documentation
- Review OpenWeatherMap API docs
- Contact the development team

## License

This project is licensed under the MIT License - see the LICENSE file for details. 