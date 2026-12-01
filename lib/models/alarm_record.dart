import 'package:flutter/material.dart';

class AlarmRecord {
  final String id;
  final String sensor;
  final String sensorLabel;
  final int timestamp;
  final int priority;

  AlarmRecord({
    required this.id,
    required this.sensor,
    required this.sensorLabel,
    required this.timestamp,
    required this.priority,
  });

  DateTime get dateTime => DateTime.fromMillisecondsSinceEpoch(timestamp);

  // Icons and colors based on the sensor
  IconData get icon => switch (sensor) {
    'F' => Icons.local_fire_department,
    'G' => Icons.gas_meter,
    'D' => Icons.doorbell,
    _ => Icons.warning,
  };

  Color get color => switch (sensor) {
    'F' => const Color(0xFFD32F2F), // Red
    'G' => const Color(0xFFF57C00), // Orange
    'D' => const Color(0xFF1976D2), // Blue
    _ => Colors.grey,
  };
}
