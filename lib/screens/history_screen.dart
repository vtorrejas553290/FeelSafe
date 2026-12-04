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
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true, // Centers the title for a modern look
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: Column(
        children: [
          // --- MODERN FILTER SECTION ---
          Container(
            color: Colors.white,
            padding: const EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: 16,
              top: 8,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Flame', 'Gas', 'Doorbell'].map((f) {
                  final isSelected = _filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ChoiceChip(
                      label: Text(f),
                      selected: isSelected,
                      onSelected: (_) => setState(() => _filter = f),
                      backgroundColor: Colors.grey.shade100,
                      selectedColor: const Color(0xFFB71C1C),
                      showCheckmark:
                          false, // Removes the checkmark for a cleaner look
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        fontSize: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFFB71C1C)
                              : Colors.transparent,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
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
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.history_rounded,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No $_filter alarms recorded',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: _filteredAlarms.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final a = _filteredAlarms[index];
                      final df = DateFormat('MMMM d, y • hh:mm a');

                      return Card(
                        elevation: 2, // Adds a very subtle shadow
                        shadowColor: Colors.black.withOpacity(0.05),
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          // Removed the hard border for a cleaner, borderless look
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              // Icon
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: a.color.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(a.icon, color: a.color, size: 28),
                              ),
                              const SizedBox(width: 16),

                              // Text Details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      a.sensorLabel,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 17,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      df.format(a.dateTime),
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: Colors.black54,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Priority Badge
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: a.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'P${a.priority}',
                                  style: TextStyle(
                                    color: a.color,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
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
