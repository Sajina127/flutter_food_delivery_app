import 'package:firebase_core/firebase_core.dart';

// This expects a generated firebase_options.dart created by FlutterFire CLI.
// Run:
// flutterfire configure
// and ensure firebase_options.dart is placed under lib/.
import '../firebase_options.dart';

class FirebaseInitializer {
  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
}

