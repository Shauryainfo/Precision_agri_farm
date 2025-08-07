import 'package:flutter/material.dart';

enum ActivityType { 
  irrigation, 
  fertilization, 
  sensor_alert, 
  weather_alert, 
  field_maintenance, 
  crop_harvest, 
  system_update 
}

enum ActivityPriority { low, medium, high, critical }

class ActivityModel {
  final String id;
  final String title;
  final String description;
  final ActivityType type;
  final ActivityPriority priority;
  final String? fieldId;
  final String? sensorId;
  final DateTime timestamp;
  final bool isRead;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  ActivityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    this.fieldId,
    this.sensorId,
    required this.timestamp,
    this.isRead = false,
    this.metadata,
    required this.createdAt,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: ActivityType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => ActivityType.system_update,
      ),
      priority: ActivityPriority.values.firstWhere(
        (e) => e.toString().split('.').last == json['priority'],
        orElse: () => ActivityPriority.medium,
      ),
      fieldId: json['fieldId'],
      sensorId: json['sensorId'],
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      isRead: json['isRead'] ?? false,
      metadata: json['metadata'],
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.toString().split('.').last,
      'priority': priority.toString().split('.').last,
      'fieldId': fieldId,
      'sensorId': sensorId,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }

  IconData get icon {
    switch (type) {
      case ActivityType.irrigation:
        return Icons.water_drop;
      case ActivityType.fertilization:
        return Icons.eco;
      case ActivityType.sensor_alert:
        return Icons.sensors;
      case ActivityType.weather_alert:
        return Icons.cloud;
      case ActivityType.field_maintenance:
        return Icons.build;
      case ActivityType.crop_harvest:
        return Icons.agriculture;
      case ActivityType.system_update:
        return Icons.system_update;
    }
  }

  Color get priorityColor {
    switch (priority) {
      case ActivityPriority.low:
        return Colors.green;
      case ActivityPriority.medium:
        return Colors.orange;
      case ActivityPriority.high:
        return Colors.red;
      case ActivityPriority.critical:
        return Colors.purple;
    }
  }

  ActivityModel copyWith({
    String? id,
    String? title,
    String? description,
    ActivityType? type,
    ActivityPriority? priority,
    String? fieldId,
    String? sensorId,
    DateTime? timestamp,
    bool? isRead,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      fieldId: fieldId ?? this.fieldId,
      sensorId: sensorId ?? this.sensorId,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
    );
  }
} 