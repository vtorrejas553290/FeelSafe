import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/alarm_record.dart';

class HistoryScreen extends StatefulWidget {
  final String initialFilter;

  const HistoryScreen({super.key, this.initialFilter = 'All'});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late String _filter;
  List<AlarmRecord> _alarms = [];
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('alarms');

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _listenToFirebase();
  }

  void _listenToFirebase() {
    _dbRef.orderByChild('timestamp').onValue.listen((event) {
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

  List<AlarmRecord> get _filteredAlarms {
    if (_filter == 'All') return _alarms;
    return _alarms.where((a) => a.sensorLabel == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text(
          'Alarm History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Flame', 'Gas', 'Doorbell'].map((f) {
                  final isSelected = _filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(f),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _filter = f),
                      backgroundColor: Colors.grey.shade100,
                      selectedColor: const Color(0xFFB71C1C).withOpacity(0.2),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? const Color(0xFFB71C1C)
                            : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      checkmarkColor: const Color(0xFFB71C1C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFFB71C1C)
                              : Colors.grey.shade300,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          Expanded(
            child: _filteredAlarms.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No $_filter alarms recorded',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredAlarms.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final a = _filteredAlarms[index];
                      final df = DateFormat('MMMM d, y • hh:mm a');

                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: a.color.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(a.icon, color: a.color, size: 24),
                          ),
                          title: Text(
                            a.sensorLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              df.format(a.dateTime),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: a.color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: a.color.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              'P${a.priority}',
                              style: TextStyle(
                                color: a.color,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
