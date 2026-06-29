import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/workout_log.dart';
import 'auth_service.dart';

class FirebaseService {
  FirebaseFirestore? get _firestore {
    if (AuthService.isFirebaseAvailable) {
      return FirebaseFirestore.instance;
    }
    return null;
  }

  // Firestore path: users/{uid}/workout_logs/{logId}
  CollectionReference? _logsRef(String uid) {
    return _firestore?.collection('users').doc(uid).collection('workout_logs');
  }

  // Upload one log to Firestore
  Future<void> uploadLog(String uid, WorkoutLog log) async {
    final ref = _logsRef(uid);
    if (ref == null) return;
    await ref.doc(log.id).set(log.toFirestore());
  }

  // Delete one log from Firestore
  Future<void> deleteLog(String uid, String logId) async {
    final ref = _logsRef(uid);
    if (ref == null) return;
    await ref.doc(logId).delete();
  }

  // Fetch all logs from Firestore (used only on fresh install to restore data)
  Future<List<Map<String, dynamic>>> fetchAllLogs(String uid) async {
    final ref = _logsRef(uid);
    if (ref == null) return [];
    final snapshot = await ref.get();
    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
        .toList();
  }
}
