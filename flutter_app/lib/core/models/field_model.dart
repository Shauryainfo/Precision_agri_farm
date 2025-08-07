enum FieldStatus { active, inactive, maintenance }
enum CropType { rice, wheat, cotton, sugarcane, vegetables, fruits, other }

class FieldModel {
  final String id;
  final String name;
  final String location;
  final double area; // in acres
  final CropType cropType;
  final FieldStatus status;
  final DateTime plantedDate;
  final DateTime? harvestDate;
  final double soilMoisture;
  final double soilPh;
  final double temperature;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  FieldModel({
    required this.id,
    required this.name,
    required this.location,
    required this.area,
    required this.cropType,
    required this.status,
    required this.plantedDate,
    this.harvestDate,
    required this.soilMoisture,
    required this.soilPh,
    required this.temperature,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      location: json['location'] ?? '',
      area: (json['area'] ?? 0.0).toDouble(),
      cropType: CropType.values.firstWhere(
        (e) => e.toString().split('.').last == json['cropType'],
        orElse: () => CropType.other,
      ),
      status: FieldStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => FieldStatus.active,
      ),
      plantedDate: DateTime.parse(json['plantedDate'] ?? DateTime.now().toIso8601String()),
      harvestDate: json['harvestDate'] != null 
          ? DateTime.parse(json['harvestDate']) 
          : null,
      soilMoisture: (json['soilMoisture'] ?? 0.0).toDouble(),
      soilPh: (json['soilPh'] ?? 7.0).toDouble(),
      temperature: (json['temperature'] ?? 25.0).toDouble(),
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'area': area,
      'cropType': cropType.toString().split('.').last,
      'status': status.toString().split('.').last,
      'plantedDate': plantedDate.toIso8601String(),
      'harvestDate': harvestDate?.toIso8601String(),
      'soilMoisture': soilMoisture,
      'soilPh': soilPh,
      'temperature': temperature,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  FieldModel copyWith({
    String? id,
    String? name,
    String? location,
    double? area,
    CropType? cropType,
    FieldStatus? status,
    DateTime? plantedDate,
    DateTime? harvestDate,
    double? soilMoisture,
    double? soilPh,
    double? temperature,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FieldModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      area: area ?? this.area,
      cropType: cropType ?? this.cropType,
      status: status ?? this.status,
      plantedDate: plantedDate ?? this.plantedDate,
      harvestDate: harvestDate ?? this.harvestDate,
      soilMoisture: soilMoisture ?? this.soilMoisture,
      soilPh: soilPh ?? this.soilPh,
      temperature: temperature ?? this.temperature,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
} 