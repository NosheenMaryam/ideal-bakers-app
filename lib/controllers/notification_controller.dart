import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../cake_requests_screen.dart';
import '../models/app_models.dart';
import '../order_tracking_screen.dart';
import '../repositories/db_repository.dart';
import '../services/push_service.dart';

// CONTROLLER: listens to the messages of the logged in customer (live).
// When the bakery changes an order status, a new message arrives here, a
// small pop-up shows on the screen and the bell number goes up.
class NotificationController extends GetxController {
  final RxList<AppNotification> items = <AppNotification>[].obs;
  final RxInt unread = 0.obs;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _sub;

  @override
  void onInit() {
    super.onInit();
    // Start when a user logs in, stop when the user logs out
    _authSub = FirebaseAuth.instance.authStateChanges().listen(_onUser);
  }

  @override
  void onClose() {
    _authSub?.cancel();
    _sub?.cancel();
    super.onClose();
  }

  void _onUser(User? user) {
    _sub?.cancel();
    _sub = null;
    items.clear();
    unread.value = 0;
    if (user == null) return;

    // Phone push: ask permission and save this phone's token (verified users only)
    if (user.emailVerified) PushService.instance.start();

    bool firstLoad = true;
    _sub = FirebaseFirestore.instance
        .collection('notifications')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .listen((snap) {
          final List<AppNotification> list = snap.docs
              .map((d) => AppNotification.fromMap(d.id, d.data()))
              .toList();
          list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          items.assignAll(list);
          unread.value = list.where((n) => !n.read).length;

          // Pop-up only for NEW messages from the bakery (not the old ones)
          if (!firstLoad) {
            for (final change in snap.docChanges) {
              if (change.type == DocumentChangeType.added &&
                  !change.doc.metadata.hasPendingWrites) {
                final AppNotification n = AppNotification.fromMap(
                  change.doc.id,
                  change.doc.data() ?? {},
                );
                _popup(n);
              }
            }
          }
          firstLoad = false;
        }, onError: (e) => debugPrint('Could not load notifications: $e'));
  }

  void _popup(AppNotification n) {
    Get.snackbar(
      n.title,
      n.body,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 6),
      backgroundColor: Colors.white,
      colorText: Colors.black87,
      icon: const Icon(Icons.notifications_active, color: Color(0xFF800000)),
      onTap: (_) => open(n),
    );
  }

  // Open the order or cake request of a message and mark it as read
  void open(AppNotification n) {
    if (!n.read) {
      DbRepository.instance
          .markNotificationRead(n.id)
          .catchError((e) => debugPrint('Could not mark as read: $e'));
    }
    if (n.type == 'cake') {
      Get.to(() => const CakeRequestsScreen());
    } else if (n.refId.isNotEmpty) {
      Get.to(() => OrderTrackingScreen(orderId: n.refId));
    }
  }
}
