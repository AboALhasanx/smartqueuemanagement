import 'package:firebase_core/firebase_core.dart';

/// Centralized Firebase initialization.
///
/// Call [FirebaseService.initialize] exactly once before `runApp`.
class FirebaseService {
  FirebaseService._();

  static bool _initialized = false;

  /// Whether Firebase has been successfully initialized.
  static bool get isInitialized => _initialized;

  /// Initialize Firebase with default options.
  ///
  /// Requires `google-services.json` (Android) and/or
  /// `GoogleService-Info.plist` (iOS) to be present.
  /// After running `flutterfire configure`, uncomment the
  /// `firebase_options.dart` import in [main.dart].
  static Future<void> initialize() async {
    if (_initialized) return;
    await Firebase.initializeApp();
    _initialized = true;
  }
}
