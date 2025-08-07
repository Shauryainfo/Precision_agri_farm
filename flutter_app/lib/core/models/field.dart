class Field {
  final String id;
  final String name;
  final String cropType;
  final double area; // in hectares
  final String location;
  final DateTime plantingDate;
  final DateTime expectedHarvestDate;
  final double soilMoisture;
  final double temperature;
  final double humidity;
  final String status; // Active, Inactive, Harvested
  final Map<String, dynamic> sensorData;
  final DateTime lastUpdated;

  Field({
    required this.id,
    required this.name,
    required this.cropType,
    required this.area,
    required this.location,
    required this.plantingDate,
    required this.expectedHarvestDate,
    required this.soilMoisture,
    required this.temperature,
    required this.humidity,
    required this.status,
    required this.sensorData,
    required this.lastUpdated,
  });

  factory Field.fromMap(Map<String, dynamic> map) {
    return Field(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      cropType: map['cropType'] ?? '',
      area: (map['area'] ?? 0.0).toDouble(),
      location: map['location'] ?? '',
      plantingDate: map['plantingDate'] != null 
          ? DateTime.parse(map['plantingDate']) 
          : DateTime.now(),
      expectedHarvestDate: map['expectedHarvestDate'] != null 
          ? DateTime.parse(map['expectedHarvestDate']) 
          : DateTime.now().add(const Duration(days: 90)),
      soilMoisture: (map['soilMoisture'] ?? 0.0).toDouble(),
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      humidity: (map['humidity'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'Active',
      sensorData: Map<String, dynamic>.from(map['sensorData'] ?? {}),
      lastUpdated: map['lastUpdated'] != null 
          ? DateTime.parse(map['lastUpdated']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'cropType': cropType,
      'area': area,
      'location': location,
      'plantingDate': plantingDate.toIso8601String(),
      'expectedHarvestDate': expectedHarvestDate.toIso8601String(),
      'soilMoisture': soilMoisture,
      'temperature': temperature,
      'humidity': humidity,
      'status': status,
      'sensorData': sensorData,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  Field copyWith({
    String? id,
    String? name,
    String? cropType,
    double? area,
    String? location,
    DateTime? plantingDate,
    DateTime? expectedHarvestDate,
    double? soilMoisture,
    double? temperature,
    double? humidity,
    String? status,
    Map<String, dynamic>? sensorData,
    DateTime? lastUpdated,
  }) {
    return Field(
      id: id ?? this.id,
      name: name ?? this.name,
      cropType: cropType ?? this.cropType,
      area: area ?? this.area,
      location: location ?? this.location,
      plantingDate: plantingDate ?? this.plantingDate,
      expectedHarvestDate: expectedHarvestDate ?? this.expectedHarvestDate,
      soilMoisture: soilMoisture ?? this.soilMoisture,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      status: status ?? this.status,
      sensorData: sensorData ?? this.sensorData,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
} 