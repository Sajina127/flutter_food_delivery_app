import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Handles FCM permission, token storage and foreground message display.
class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Call once at app startup (after Firebase.initializeApp).
  static Future<void> initialize(GlobalKey<NavigatorState> navigatorKey) async {
    // Request permission (iOS / web)
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // Save token for the current user whenever it refreshes.
    await _saveToken();
    _messaging.onTokenRefresh.listen((_) => _saveToken());

    // Show a banner when a notification arrives while the app is open.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification == null) return;

      final context = navigatorKey.currentContext;
      if (context == null) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${notification.title ?? 'Notification'}: ${notification.body ?? ''}',
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    });
  }

  static Future<void> _saveToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      // Web uses vapidKey; mobile uses default.
      final token = kIsWeb
          ? await _messaging.getToken(
              vapidKey: 'YOUR_WEB_PUSH_VAPID_KEY',
            )
          : await _messaging.getToken();

      if (token == null) return;

      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(user.uid)
          .set(
        {'fcmToken': token},
        SetOptions(merge: true),
      );
    } catch (_) {
      // Token save is non-critical; silently ignore errors.
    }
  }

  /// Re-save token after login so it's always up to date.
  static Future<void> onUserLogin() => _saveToken();
}
