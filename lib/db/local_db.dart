import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';
import '../models/workout_log.dart';

class LocalDb {
  static final LocalDb instance = LocalDb._();
  static Database? _db;
  LocalDb._();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('SQLite is not supported on web.');
    }
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'fitness.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE workout_logs (
        id             TEXT PRIMARY KEY,
        date           TEXT NOT NULL,
        exercise_type  TEXT NOT NULL,
        duration_mins  INTEGER DEFAULT 0,
        calories       INTEGER DEFAULT 0,
        steps          INTEGER DEFAULT 0,
        notes          TEXT DEFAULT '',
        is_synced      INTEGER DEFAULT 0
      )
    ''');
  }

  // --- Web Fallback Helpers using SharedPreferences ---

  Future<List<WorkoutLog>> _getWebLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final String? logsJson = prefs.getString('web_workout_logs');
    if (logsJson == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(logsJson);
      return decoded
          .map((map) => WorkoutLog.fromMap(Map<String, dynamic>.from(map)))
          .toList();
    } catch (e) {
      print("Failed to parse web logs: $e");
      return [];
    }
  }

  Future<void> _saveWebLogs(List<WorkoutLog> logs) async {
    final prefs = await SharedPreferences.getInstance();
    final String logsJson = jsonEncode(logs.map((l) => l.toMap()).toList());
    await prefs.setString('web_workout_logs', logsJson);
  }

  // --- Public Database API with Web/Native Routing ---

  // Insert new workout log
  Future<void> insertLog(WorkoutLog log) async {
    if (kIsWeb) {
      final logs = await _getWebLogs();
      final index = logs.indexWhere((l) => l.id == log.id);
      if (index != -1) {
        logs[index] = log;
      } else {
        logs.add(log);
      }
      await _saveWebLogs(logs);
      return;
    }

    final db = await database;
    await db.insert('workout_logs', log.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Get all logs for a specific date (used by dashboard today summary)
  Future<List<WorkoutLog>> getLogsForDate(String date) async {
    if (kIsWeb) {
      final logs = await _getWebLogs();
      final filtered = logs.where((l) => l.date == date).toList();
      // Sort descending (latest added first). In web logs list, the last added is at the end.
      return filtered.reversed.toList();
    }

    final db = await database;
    final rows = await db.query('workout_logs',
        where: 'date = ?', whereArgs: [date], orderBy: 'rowid DESC');
    return rows.map(WorkoutLog.fromMap).toList();
  }

  // Get logs for last 7 days (used by weekly bar chart)
  Future<List<WorkoutLog>> getLast7Days() async {
    final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 6));
    final cutoff = DateFormat('yyyy-MM-dd').format(sevenDaysAgo);

    if (kIsWeb) {
      final logs = await _getWebLogs();
      final filtered = logs.where((l) => l.date.compareTo(cutoff) >= 0).toList();
      filtered.sort((a, b) => a.date.compareTo(b.date));
      return filtered;
    }

    final db = await database;
    final rows = await db.query('workout_logs',
        where: 'date >= ?', whereArgs: [cutoff], orderBy: 'date ASC');
    return rows.map(WorkoutLog.fromMap).toList();
  }

  // Get all logs for history screen
  Future<List<WorkoutLog>> getAllLogs() async {
    if (kIsWeb) {
      final logs = await _getWebLogs();
      // Sort by date descending
      logs.sort((a, b) => b.date.compareTo(a.date));
      return logs;
    }

    final db = await database;
    final rows =
        await db.query('workout_logs', orderBy: 'date DESC, rowid DESC');
    return rows.map(WorkoutLog.fromMap).toList();
  }

  // Delete a log by id
  Future<void> deleteLog(String id) async {
    if (kIsWeb) {
      final logs = await _getWebLogs();
      logs.removeWhere((l) => l.id == id);
      await _saveWebLogs(logs);
      return;
    }

    final db = await database;
    await db.delete('workout_logs', where: 'id = ?', whereArgs: [id]);
  }

  // Get all logs not yet synced to Firebase
  Future<List<WorkoutLog>> getUnsyncedLogs() async {
    if (kIsWeb) {
      final logs = await _getWebLogs();
      return logs.where((l) => !l.isSynced).toList();
    }

    final db = await database;
    final rows = await db.query('workout_logs', where: 'is_synced = 0');
    return rows.map(WorkoutLog.fromMap).toList();
  }

  // Mark a log as synced after successful Firebase upload
  Future<void> markSynced(String id) async {
    if (kIsWeb) {
      final logs = await _getWebLogs();
      final index = logs.indexWhere((l) => l.id == id);
      if (index != -1) {
        final oldLog = logs[index];
        logs[index] = WorkoutLog(
          id: oldLog.id,
          date: oldLog.date,
          exerciseType: oldLog.exerciseType,
          durationMins: oldLog.durationMins,
          calories: oldLog.calories,
          steps: oldLog.steps,
          notes: oldLog.notes,
          isSynced: true,
        );
        await _saveWebLogs(logs);
      }
      return;
    }

    final db = await database;
    await db.update('workout_logs', {'is_synced': 1},
        where: 'id = ?', whereArgs: [id]);
  }
}
