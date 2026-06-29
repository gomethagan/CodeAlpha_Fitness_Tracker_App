import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  static bool isFirebaseAvailable = false;

  // Sign in anonymously — gives each device a unique UID
  // Called once on app start from main.dart
  Future<String> getOrCreateUid() async {
    if (isFirebaseAvailable) {
      try {
        final FirebaseAuth auth = FirebaseAuth.instance;
        User? user = auth.currentUser;
        if (user == null) {
          final userCredential = await auth.signInAnonymously();
          user = userCredential.user;
        }
        if (user != null) {
          return user.uid;
        }
      } catch (e) {
        print("Firebase Auth failed, falling back to local UID: $e");
      }
    }

    // Fallback: Generate a local UUID and store it in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    String? localUid = prefs.getString('local_uid');
    if (localUid == null) {
      localUid = const Uuid().v4();
      await prefs.setString('local_uid', localUid);
    }
    return localUid;
  }
}
