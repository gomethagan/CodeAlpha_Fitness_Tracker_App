import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'controllers/dashboard_controller.dart';
import 'controllers/log_controller.dart';
import 'screens/dashboard_screen.dart';
import 'services/auth_service.dart';
import 'services/sync_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try to initialize Firebase, if it fails, fallback gracefully to offline-only mode
  try {
    await Firebase.initializeApp(
      options: kIsWeb
          ? const FirebaseOptions(
              apiKey: "AIzaSyAmganCGfrNJNq8YDySZVXDbk6LfXuFzao",
              appId: "1:701305868810:web:YOUR_WEB_APP_ID_HERE", // Replace with your Web App ID if using Chrome
              messagingSenderId: "701305868810",
              projectId: "fitness-tracker-app-abbcc",
              storageBucket: "fitness-tracker-app-abbcc.firebasestorage.app",
            )
          : null, // Android/iOS reads from google-services.json automatically
    );
    AuthService.isFirebaseAvailable = true;
    print("Firebase initialized successfully!");
  } catch (e) {
    AuthService.isFirebaseAvailable = false;
    print("Firebase initialization failed/skipped (running in offline local-only mode): $e");
  }

  // Get or create device/user UID
  final uid = await AuthService().getOrCreateUid();

  // Sync pending logs in background if online and Firebase is available
  if (AuthService.isFirebaseAvailable) {
    // Avoid blocking UI start, run sync in background
    SyncService().syncPendingLogs(uid).catchError((err) {
      print("Background sync error: $err");
    });
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DashboardController()),
        ChangeNotifierProvider(create: (_) => LogController()),
      ],
      child: MyApp(uid: uid),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String uid;

  const MyApp({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness Tracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1D9E75),
          primary: const Color(0xFF1D9E75),
        ),
        useMaterial3: true,
      ),
      home: DashboardScreen(uid: uid),
    );
  }
}
