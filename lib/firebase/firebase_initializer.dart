import 'package:firebase_core/firebase_core.dart';
import '../core/utils/utils.dart';
import 'firebase_options.dart';

class FirebaseInitializer {
  static Future<void> initialize() async {
    try {
      LoggerUtils.info('Initializing Firebase...');

      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      LoggerUtils.info('Firebase initialized successfully');
    } catch (e, stackTrace) {
      // Allow app to run without Firebase (useful for development/testing)
      // Firebase errors are logged but not blocking
      LoggerUtils.error(
          'Firebase initialization failed, app will continue without Firebase',
          e,
          stackTrace);
    }
  }

  static bool get isInitialized => Firebase.apps.isNotEmpty;
}
