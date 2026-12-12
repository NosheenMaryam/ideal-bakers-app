import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../widgets.dart';

// Turns Firebase error codes into simple messages
String authMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'user-not-found':
      return 'No account found with this email.';
    case 'wrong-password':
    case 'invalid-credential':
      return 'Invalid email or password.';
    case 'email-already-in-use':
      return 'This email is already registered. Please login.';
    case 'weak-password':
      return 'Password should be at least 6 characters.';
    case 'invalid-email':
      return 'Please enter a valid email address.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'too-many-requests':
      return 'Too many attempts. Please try again later.';
    case 'network-request-failed':
      return 'No internet connection. Please try again.';
    default:
      return e.message ?? 'Authentication failed. Please try again.';
  }
}

// Ask first, then logout (the controller signs out and opens Login)
Future<void> confirmAndLogout(BuildContext context) async {
  final bool ok = await confirmDialog(
    context,
    title: 'Logout?',
    message: 'Do you want to logout from your account?',
    yesLabel: 'Logout',
    noLabel: 'Cancel',
  );
  if (!ok) return;
  await Get.find<AuthController>().logout();
}
