import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../cake_requests_screen.dart';
import '../config.dart';
import '../order_tracking_screen.dart';
import '../repositories/db_repository.dart';

// Phone push notifications (Firebase Cloud Messaging).
//  1. asks the user for permission,
//  2. saves the phone's token in Firestore (users/{uid}.fcmTokens),
//  3. opens the right screen when the user taps a notification.
// The push message itself is sent by the website server (see PUSH_SETUP.md).
class PushService {
  PushService._();

  static final PushService instance = PushService._();

  String? _token;
  bool _started = false;
  StreamSubscription<String>? _refreshSub;
  StreamSubscription<RemoteMessage>? _openedSub;

  // Shows the real reason on the phone (no computer needed)
  Future<String> diagnose() async {
    final StringBuffer r = StringBuffer();
    try {
      final User? u = FirebaseAuth.instance.currentUser;
      r.writeln('Logged in: ${u != null}');
      r.writeln('Email verified: ${u?.emailVerified}');
      final FirebaseMessaging m = FirebaseMessaging.instance;
      final NotificationSettings s = await m.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      r.writeln('Permission: ${s.authorizationStatus.name}');
      if (s.authorizationStatus == AuthorizationStatus.denied) {
        r.writeln('-> Open phone Settings > Apps > Ideal Bakers > '
            'Notifications and turn them ON.');
      }
      String? token;
      try {
        token = await m.getToken();
        r.writeln('Phone token: ${token == null ? 'NONE' : 'OK'}');
      } catch (e) {
        r.writeln('Token error: $e');
      }
      if (token != null) {
        try {
          _token = token;
          await DbRepository.instance.saveFcmToken(token);
          r.writeln('Saved to your account: YES');
          r.writeln('Push is ready. Ask the bakery to change an order status.');
        } catch (e) {
          r.writeln('Save error: $e');
        }
      }
    } catch (e) {
      r.writeln('Error: $e');
    }
    return r.toString();
  }

  Future<void> start() async {
    if (_started) return;
    _started = true;

    try {
      // Chrome needs the web push key. Without it, skip push on the web.
      if (kIsWeb && AppConfig.vapidKey.isEmpty) {
        debugPrint('Push skipped on web: set AppConfig.vapidKey first.');
        _started = false;
        return;
      }

      final FirebaseMessaging messaging = FirebaseMessaging.instance;

      final NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('Push: the user did not allow notifications.');
        _started = false;
        return;
      }

      final String? token = await messaging.getToken(
        vapidKey: kIsWeb ? AppConfig.vapidKey : null,
      );
      if (token != null) {
        _token = token;
        await DbRepository.instance.saveFcmToken(token);
      }

      // Firebase can change the token later: save the new one
      _refreshSub = messaging.onTokenRefresh.listen((String newToken) async {
        _token = newToken;
        try {
          await DbRepository.instance.saveFcmToken(newToken);
        } catch (e) {
          debugPrint('Could not save the new push token: $e');
        }
      });

      // User taps a notification while the app is in the background
      _openedSub = FirebaseMessaging.onMessageOpenedApp.listen(
        (RemoteMessage m) => _open(m.data),
      );

      // User taps a notification while the app was closed
      final RemoteMessage? initial = await messaging.getInitialMessage();
      if (initial != null) {
        // wait until the splash screen has finished
        Future.delayed(const Duration(seconds: 4), () => _open(initial.data));
      }
    } catch (e) {
      debugPrint('Push setup failed: $e');
      _started = false;
    }
  }

  // Called on logout (while still logged in)
  Future<void> stop() async {
    await _refreshSub?.cancel();
    await _openedSub?.cancel();
    _refreshSub = null;
    _openedSub = null;
    _started = false;

    final String? token = _token;
    _token = null;
    if (token != null) {
      try {
        await DbRepository.instance.removeFcmToken(token);
      } catch (e) {
        debugPrint('Could not remove the push token: $e');
      }
    }
  }

  void _open(Map<String, dynamic> data) {
    final String type = (data['type'] ?? '').toString();
    final String refId = (data['refId'] ?? '').toString();

    if (type == 'cake') {
      Get.to(() => const CakeRequestsScreen());
    } else if (refId.isNotEmpty) {
      Get.to(() => OrderTrackingScreen(orderId: refId));
    }
  }
}
