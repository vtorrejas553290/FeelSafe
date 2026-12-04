import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/alarm_record.dart';
import 'history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<AlarmRecord> _alarms = [];
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('alarms');

  @override
  void initState() {
    super.initState();
    _listenToFirebase();
  }

  void _listenToFirebase() {
    _dbRef.orderByChild('timestamp').limitToLast(50).onValue.listen((event) {
      final data = event.snapshot.value;
      final list = <AlarmRecord>[];

      if (data is Map) {
        data.forEach((key, value) {
          final map = value as Map<dynamic, dynamic>;
          list.add(
            AlarmRecord(
              id: key.toString(),
              sensor: map['sensor'] ?? 'N',
              sensorLabel: map['sensorLabel'] ?? 'Unknown',
              timestamp: map['timestamp'] ?? 0,
              priority: map['priority'] ?? 99,
            ),
          );
        });
      }

      list.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      setState(() {
        _alarms = list;
      });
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
        backgroundColor: Colors.white,
        elevation: 0,
        // --- MODERN APPBAR WITH LOGO ---
        title: Row(
          children: [
            // The Logo Image
            Image.asset(
              'assets/feelsafe_logo.png',
              height: 36,
              width: 36,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 12),
            // The App Name
            const Text(
              'FeelSafe',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: Color(0xFFB71C1C), // Maroon theme color
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black54),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // --- MODERN GREETING HEADER ---
          const Text(
            'Dashboard',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: -1.0,
            ),
          ),
          const Text(
            'Monitoring your safety in real-time',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 20),

          _statusCard(),
          const SizedBox(height: 20),

          if (latest != null) _latestAlarmCard(latest) else _emptyStateCard(),
          const SizedBox(height: 24),

          _statsRow(),
          const SizedBox(height: 24),

          _recentList(),
        ],
      ),
    );
  }

  Widget _emptyStateCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20), // More rounded corners
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: const Padding(
        padding: EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            'No alarms yet. All clear!',
            style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
          ),
        ),
      ),
    );
  }

  Widget _statusCard() {
    return Card(
      elevation: 0,
      color: Colors.green.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.green.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.wifi_tethering,
                color: Colors.green.shade800,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'System Online',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Sensor unit connected • Bracelet linked',
                    style: TextStyle(fontSize: 13, color: Colors.black54),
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
      elevation: 6,
      shadowColor: a.color.withOpacity(0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [a.color.withOpacity(0.1), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'LATEST ALARM',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                    color: a.color,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Priority ${a.priority}',
                    style: TextStyle(
                      fontSize: 11,
                      color: a.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(a.icon, size: 40, color: a.color),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.sensorLabel.toUpperCase(),
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: a.color,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        df.format(a.dateTime),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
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

  Widget _statsRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 4.0, bottom: 12.0),
          child: Text(
            'Total Activity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        Row(
          children: [
            _statTile(
              'Flame',
              Icons.local_fire_department,
              const Color(0xFFD32F2F),
              _countLast24h('F'),
              'Flame',
            ),
            const SizedBox(width: 12),
            _statTile(
              'Gas',
              Icons.gas_meter,
              const Color(0xFFF57C00),
              _countLast24h('G'),
              'Gas',
            ),
            const SizedBox(width: 12),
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
          borderRadius: BorderRadius.circular(20),
          onTap: () => _goToHistory(filterCode),
          child: Card(
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              child: Column(
                children: [
                  Icon(icon, color: color, size: 30),
                  const SizedBox(height: 12),
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'last 24h',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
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
              child: const Text(
                'See all →',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: Colors.grey.shade200),
          ),
          child: _alarms.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Center(
                    child: Text(
                      "Waiting for data...",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _alarms.length > 5 ? 5 : _alarms.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Colors.grey.shade100),
                  itemBuilder: (context, index) {
                    final a = _alarms[index];
                    final df = DateFormat('MMM d • hh:mm a');
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: a.color.withOpacity(0.15),
                        child: Icon(a.icon, color: a.color, size: 20),
                      ),
                      title: Text(
                        a.sensorLabel,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      subtitle: Text(
                        df.format(a.dateTime),
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        size: 20,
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
