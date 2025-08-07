import 'package:flutter/material.dart';

enum SensorType { moisture, temperature, ph, npk, humidity, light }
enum SensorStatus { active, inactive, maintenance, error }

class SensorModel {
  final String id;
  final String name;
  final String fieldId;
  final SensorType type;
  final SensorStatus status;
  final double currentValue;
  final String unit;
  final double minThreshold;
  final double maxThreshold;
  final DateTime lastReading;
  final DateTime lastMaintenance;
  final String? location;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  SensorModel({
    required this.id,
    required this.name,
    required this.fieldId,
    required this.type,
    required this.status,
    required this.currentValue,
    required this.unit,
    required this.minThreshold,
    required this.maxThreshold,
    required this.lastReading,
    required this.lastMaintenance,
    this.location,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SensorModel.fromJson(Map<String, dynamic> json) {
    return SensorModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      fieldId: json['fieldId'] ?? '',
      type: SensorType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => SensorType.moisture,
      ),
      status: SensorStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => SensorStatus.active,
      ),
      currentValue: (json['currentValue'] ?? 0.0).toDouble(),
      unit: json['unit'] ?? '',
      minThreshold: (json['minThreshold'] ?? 0.0).toDouble(),
      maxThreshold: (json['maxThreshold'] ?? 100.0).toDouble(),
      lastReading: DateTime.parse(json['lastReading'] ?? DateTime.now().toIso8601String()),
      lastMaintenance: DateTime.parse(json['lastMaintenance'] ?? DateTime.now().toIso8601String()),
      location: json['location'],
      notes: json['notes'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      updatedAt: DateTime.parse(json['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'fieldId': fieldId,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'currentValue': currentValue,
      'unit': unit,
      'minThreshold': minThreshold,
      'maxThreshold': maxThreshold,
      'lastReading': lastReading.toIso8601String(),
      'lastMaintenance': lastMaintenance.toIso8601String(),
      'location': location,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool get isAlert {
    return currentValue < minThreshold || currentValue > maxThreshold;
  }

  String get statusText {
    switch (status) {
      case SensorStatus.active:
        return 'Active';
      case SensorStatus.inactive:
        return 'Inactive';
      case SensorStatus.maintenance:
        return 'Maintenance';
      case SensorStatus.error:
        return 'Error';
    }
  }

  Color get statusColor {
    switch (status) {
      case SensorStatus.active:
        return Colors.green;
      case SensorStatus.inactive:
        return Colors.grey;
      case SensorStatus.maintenance:
        return Colors.orange;
      case SensorStatus.error:
        return Colors.red;
    }
  }

  SensorModel copyWith({
    String? id,
    String? name,
    String? fieldId,
    SensorType? type,
    SensorStatus? status,
    double? currentValue,
    String? unit,
    double? minThreshold,
    double? maxThreshold,
    DateTime? lastReading,
    DateTime? lastMaintenance,
    String? location,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SensorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      fieldId: fieldId ?? this.fieldId,
      type: type ?? this.type,
      status: status ?? this.status,
      currentValue: currentValue ?? this.currentValue,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      maxThreshold: maxThreshold ?? this.maxThreshold,
      lastReading: lastReading ?? this.lastReading,
      lastMaintenance: lastMaintenance ?? this.lastMaintenance,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
} 