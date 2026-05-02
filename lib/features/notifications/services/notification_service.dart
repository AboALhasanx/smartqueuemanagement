import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';

/// Service for handling Firebase Cloud Messaging (push notifications).
class NotificationService {
  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;

  NotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Initializes FCM: requests permission, gets the token, and sets up
  /// foreground message handling.
  Future<void> initialize({required String userId}) async {
    // Request notification permission (iOS)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      // User declined; we can still function without push notifications.
      return;
    }

    // Get FCM token
    final token = await _messaging.getToken();
    if (token != null) {
      await _saveFcmToken(userId: userId, token: token);
    }

    // Listen for token refresh
    _messaging.onTokenRefresh.listen((newToken) {
      _saveFcmToken(userId: userId, token: newToken);
    });

    // Handle messages while app is in foreground
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
  }

  Future<void> _saveFcmToken({
    required String userId,
    required String token,
  }) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .update({'fcmToken': token});
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // This is where you'd show a local notification or update UI.
    // For now, we just log the payload.
    // ignore: avoid_print
    print('Foreground message: ${message.notification?.title}');
  }
}
