import 'package:connectivity_plus/connectivity_plus.dart';
import '../db/local_db.dart';
import '../models/workout_log.dart';
import 'auth_service.dart';
import 'firebase_service.dart';

class SyncService {
  final LocalDb _localDb = LocalDb.instance;
  final FirebaseService _firebaseService = FirebaseService();

  // Called on app start and after every new log is saved
  Future<void> syncPendingLogs(String uid) async {
    // If Firebase isn't initialized, we don't sync
    if (!AuthService.isFirebaseAvailable) return;

    // Check internet connectivity
    try {
      final result = await Connectivity().checkConnectivity();
      if (result == ConnectivityResult.none) return;
    } catch (e) {
      print("Connectivity check failed, skipping sync: $e");
      return;
    }

    // Get all unsynced logs from SQLite
    final List<WorkoutLog> unsyncedLogs = await _localDb.getUnsyncedLogs();
    if (unsyncedLogs.isEmpty) return;

    // Push each one to Firestore
    for (final WorkoutLog log in unsyncedLogs) {
      try {
        await _firebaseService.uploadLog(uid, log);
        await _localDb.markSynced(log.id);
      } catch (e) {
        print("Failed to sync log ${log.id}: $e");
        // Skip failed log — will retry next time
        continue;
      }
    }
  }
}
