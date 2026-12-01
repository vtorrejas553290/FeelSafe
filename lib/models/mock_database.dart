import 'alarm_record.dart';

class MockDatabase {
  // This is our shared fake database list
  static List<AlarmRecord> alarms = [
    AlarmRecord(
      id: '1',
      sensor: 'F',
      sensorLabel: 'Flame',
      timestamp: DateTime.now()
          .subtract(const Duration(minutes: 5))
          .millisecondsSinceEpoch,
      priority: 1,
    ),
    AlarmRecord(
      id: '2',
      sensor: 'G',
      sensorLabel: 'Gas',
      timestamp: DateTime.now()
          .subtract(const Duration(hours: 2))
          .millisecondsSinceEpoch,
      priority: 2,
    ),
    AlarmRecord(
      id: '3',
      sensor: 'D',
      sensorLabel: 'Doorbell',
      timestamp: DateTime.now()
          .subtract(const Duration(hours: 5))
          .millisecondsSinceEpoch,
      priority: 3,
    ),
    AlarmRecord(
      id: '4',
      sensor: 'F',
      sensorLabel: 'Flame',
      timestamp: DateTime.now()
          .subtract(const Duration(days: 1, hours: 3))
          .millisecondsSinceEpoch,
      priority: 1,
    ),
  ];
}
