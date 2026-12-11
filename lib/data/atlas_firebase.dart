import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class AtlasFirebase {
  static const firestoreEmulatorPort = int.fromEnvironment(
    'ATLAS_FIRESTORE_EMULATOR_PORT',
    defaultValue: 8080,
  );
  static Future<void>? _pending;
  static const local = bool.fromEnvironment(
    'ATLAS_FIREBASE_EMULATORS',
    defaultValue: true,
  );

  static Future<void> ready() =>
      _pending ??= _initialize().catchError((Object error) {
        _pending = null;
        throw error;
      });

  static Future<void> _initialize() async {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: local
            ? const FirebaseOptions(
                apiKey: 'demo-qazaq-atlas',
                appId: '1:1234567890:android:0123456789abcdef',
                messagingSenderId: '1234567890',
                projectId: 'demo-qazaq-atlas',
              )
            : const FirebaseOptions(
                apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
                appId: String.fromEnvironment('FIREBASE_APP_ID'),
                messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
                projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
                authDomain: String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
              ),
      );
    }
    if (local) {
      await FirebaseAuth.instance.useAuthEmulator(
        '127.0.0.1',
        9099,
        automaticHostMapping: false,
      );
      FirebaseFirestore.instance.useFirestoreEmulator(
        '127.0.0.1',
        firestoreEmulatorPort,
        automaticHostMapping: false,
      );
    }
  }
}
