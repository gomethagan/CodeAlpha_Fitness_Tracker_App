import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/workout_log.dart';
import '../db/local_db.dart';
import '../services/firebase_service.dart';
import '../widgets/activity_card.dart';

class HistoryScreen extends StatefulWidget {
  final String uid;

  const HistoryScreen({super.key, required this.uid});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<WorkoutLog> _logs = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    setState(() {
      _isLoading = true;
    });
    final logs = await LocalDb.instance.getAllLogs();
    setState(() {
      _logs = logs;
      _isLoading = false;
    });
  }

  Future<void> _deleteLog(String id) async {
    // Delete from Local DB
    await LocalDb.instance.deleteLog(id);
    // Delete from Firebase
    await FirebaseService().deleteLog(widget.uid, id);

    // Update local state list
    setState(() {
      _logs.removeWhere((log) => log.id == id);
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Workout deleted'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Group logs and return list of widgets or structured data
  List<dynamic> _buildListItems() {
    final List<dynamic> items = [];
    String lastDate = '';

    for (final log in _logs) {
      if (log.date != lastDate) {
        lastDate = log.date;
        items.add(lastDate); // Add date header as a String
      }
      items.add(log); // Add the workout log
    }

    return items;
  }

  String _formatHeaderDate(String dateStr) {
    try {
      final parsedDate = DateTime.parse(dateStr);
      final today = DateTime.now();
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      if (DateFormat('yyyy-MM-dd').format(parsedDate) == DateFormat('yyyy-MM-dd').format(today)) {
        return 'Today';
      } else if (DateFormat('yyyy-MM-dd').format(parsedDate) == DateFormat('yyyy-MM-dd').format(yesterday)) {
        return 'Yesterday';
      } else {
        return DateFormat('EEEE, d MMMM').format(parsedDate);
      }
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _buildListItems();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Workout History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[850],
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history_toggle_off,
                        size: 64,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No workouts logged yet',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    if (item is String) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 16, top: 16, bottom: 8),
                        child: Text(
                          _formatHeaderDate(item),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[500],
                            letterSpacing: 0.5,
                          ),
                        ),
                      );
                    }

                    final log = item as WorkoutLog;
                    return Dismissible(
                      key: Key(log.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (direction) => _deleteLog(log.id),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20.0),
                        color: Colors.red[600],
                        child: const Icon(
                          Icons.delete,
                          color: Colors.white,
                        ),
                      ),
                      child: ActivityCard(log: log),
                    );
                  },
                ),
    );
  }
}
