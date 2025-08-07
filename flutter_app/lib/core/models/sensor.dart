class Sensor {
  final String id;
  final String name;
  final String type; // temperature, humidity, soil_moisture, ph, npk
  final String fieldId;
  final String location;
  final double currentValue;
  final String unit;
  final String status; // Online, Offline, Maintenance
  final DateTime lastReading;
  final Map<String, dynamic> readings; // Historical data
  final bool isActive;

  Sensor({
    required this.id,
    required this.name,
    required this.type,
    required this.fieldId,
    required this.location,
    required this.currentValue,
    required this.unit,
    required this.status,
    required this.lastReading,
    required this.readings,
    required this.isActive,
  });

  factory Sensor.fromMap(Map<String, dynamic> map) {
    return Sensor(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      fieldId: map['fieldId'] ?? '',
      location: map['location'] ?? '',
      currentValue: (map['currentValue'] ?? 0.0).toDouble(),
      unit: map['unit'] ?? '',
      status: map['status'] ?? 'Online',
      lastReading: map['lastReading'] != null 
          ? DateTime.parse(map['lastReading']) 
          : DateTime.now(),
      readings: Map<String, dynamic>.from(map['readings'] ?? {}),
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'fieldId': fieldId,
      'location': location,
      'currentValue': currentValue,
      'unit': unit,
      'status': status,
      'lastReading': lastReading.toIso8601String(),
      'readings': readings,
      'isActive': isActive,
    };
  }

  Sensor copyWith({
    String? id,
    String? name,
    String? type,
    String? fieldId,
    String? location,
    double? currentValue,
    String? unit,
    String? status,
    DateTime? lastReading,
    Map<String, dynamic>? readings,
    bool? isActive,
  }) {
    return Sensor(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      fieldId: fieldId ?? this.fieldId,
      location: location ?? this.location,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      lastReading: lastReading ?? this.lastReading,
      readings: readings ?? this.readings,
      isActive: isActive ?? this.isActive,
    );
  }
} 