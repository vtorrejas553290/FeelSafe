import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/alarm_record.dart';
import '../models/mock_database.dart';
import 'history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<AlarmRecord> get _alarms => MockDatabase.alarms;

  void _simulateAlarm(String sensorCode) {
    final labels = {'F': 'Flame', 'G': 'Gas', 'D': 'Doorbell'};
    final priorities = {'F': 1, 'G': 2, 'D': 3};

    setState(() {
      MockDatabase.alarms.insert(
        0,
        AlarmRecord(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          sensor: sensorCode,
          sensorLabel: labels[sensorCode]!,
          timestamp: DateTime.now().millisecondsSinceEpoch,
          priority: priorities[sensorCode]!,
        ),
      );
    });
  }

  int _countLast24h(String sensor) {
    final cutoff = DateTime.now()
        .subtract(const Duration(hours: 24))
        .millisecondsSinceEpoch;
    if (sensor == 'All') {
      return _alarms.where((a) => a.timestamp >= cutoff).length;
    }
    return _alarms
        .where((a) => a.sensor == sensor && a.timestamp >= cutoff)
        .length;
  }

  void _goToHistory(String filter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoryScreen(initialFilter: filter),
      ),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    final latest = _alarms.isNotEmpty ? _alarms.first : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Safe-Alert',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            Text(
              'Hearing-impaired monitoring',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _statusCard(),
          const SizedBox(height: 16),
          if (latest != null) _latestAlarmCard(latest),
          const SizedBox(height: 16),
          _statsRow(),
          const SizedBox(height: 24),
          _recentList(),
          const SizedBox(height: 32),

          // TEMPORARY TEST BUTTONS
          const Text(
            "Test UI (Simulate ESP32 Alerts):",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => _simulateAlarm('F'),
                child: const Text(
                  "Flame",
                  style: TextStyle(color: Colors.white),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () => _simulateAlarm('G'),
                child: const Text("Gas", style: TextStyle(color: Colors.white)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                onPressed: () => _simulateAlarm('D'),
                child: const Text(
                  "Door",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusCard() {
    return Card(
      elevation: 0,
      color: Colors.green.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.green.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green.shade700, size: 32),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'System Status',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Sensor unit online • Bracelet linked',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _latestAlarmCard(AlarmRecord a) {
    final df = DateFormat('MMM d, y • hh:mm:ss a');
    return Card(
      elevation: 4,
      shadowColor: a.color.withOpacity(0.4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [a.color.withOpacity(0.15), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LATEST ALARM',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.2,
                fontWeight: FontWeight.bold,
                color: a.color,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(a.icon, size: 36, color: a.color),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.sensorLabel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: a.color,
                        ),
                      ),
                      Text(
                        df.format(a.dateTime),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: a.color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Priority ${a.priority}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- UPDATED STATS ROW WITH TOTAL HEADER (No Number) ---
  Widget _statsRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Total Header
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'Total Activity',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),

        // 3 Clickable Cards
        Row(
          children: [
            _statTile(
              'Flame',
              Icons.local_fire_department,
              const Color(0xFFD32F2F),
              _countLast24h('F'),
              'Flame',
            ),
            const SizedBox(width: 8),
            _statTile(
              'Gas',
              Icons.gas_meter,
              const Color(0xFFF57C00),
              _countLast24h('G'),
              'Gas',
            ),
            const SizedBox(width: 8),
            _statTile(
              'Door',
              Icons.doorbell,
              const Color(0xFF1976D2),
              _countLast24h('D'),
              'Doorbell',
            ),
          ],
        ),
      ],
    );
  }

  Widget _statTile(
    String label,
    IconData icon,
    Color color,
    int count,
    String filterCode,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _goToHistory(filterCode),
          child: Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: Colors.grey.shade300),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                children: [
                  Icon(icon, color: color, size: 28),
                  const SizedBox(height: 8),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'last 24h',
                    style: TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _recentList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            TextButton(
              onPressed: () => _goToHistory('All'),
              child: const Text('See all →'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _alarms.length > 5 ? 5 : _alarms.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final a = _alarms[index];
              final df = DateFormat('MMM d • hh:mm a');
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: a.color.withOpacity(0.15),
                  child: Icon(a.icon, color: a.color, size: 20),
                ),
                title: Text(
                  a.sensorLabel,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  df.format(a.dateTime),
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: Colors.grey,
                ),
                onTap: () => _goToHistory(a.sensorLabel),
              );
            },
          ),
        ),
      ],
    );
  }
}
