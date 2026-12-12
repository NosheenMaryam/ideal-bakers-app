import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../home_screen.dart';
import '../login_screen.dart';
import '../models/user_model.dart';
import '../services/auth_helpers.dart';
import '../services/push_service.dart';
import '../repositories/db_repository.dart';

// CONTROLLER: all login / register / logout logic lives here.
class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final RxBool isLoading = false.obs;
  final Rxn<UserModel> user = Rxn<UserModel>();

  @override
  void onInit() {
    super.onInit();
    final User? u = _auth.currentUser;
    if (u != null) user.value = UserModel.fromFirebase(u);
  }

  // Session is kept by Firebase. Only verified emails are allowed in.
  bool get isLoggedIn {
    final User? u = _auth.currentUser;
    return u != null && u.emailVerified;
  }

  void _message(String title, String text) {
    Get.snackbar(
      title,
      text,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 5),
      backgroundColor: Colors.white,
      colorText: Colors.black87,
    );
  }

  // ---------- REGISTER ----------
  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    isLoading.value = true;
    try {
      final UserCredential cred = await _auth
          .createUserWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 20));
      final User? u = cred.user;
      if (u == null) throw Exception('Account could not be created.');

      await u.updateDisplayName(name);
      await u.sendEmailVerification();

      // Save the profile while the user is still signed in
      try {
        await DbRepository.instance
            .createUserProfile(uid: u.uid, name: name, email: email)
            .timeout(const Duration(seconds: 8));
      } catch (e) {
        debugPrint('Could not save profile: $e');
      }

      // User must verify the email first, so sign out for now
      await _auth.signOut();
      user.value = null;

      _message(
        'Verify your email',
        'We sent a verification link to $email. Open it, then login.',
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _message('Sign up failed', authMessage(e));
      return false;
    } on TimeoutException {
      _message(
        'No connection',
        'Could not reach Firebase. Check your internet and try again.',
      );
      return false;
    } catch (e) {
      _message('Error', '$e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ---------- LOGIN ----------
  Future<bool> login(String email, String password) async {
    isLoading.value = true;
    try {
      final UserCredential cred = await _auth
          .signInWithEmailAndPassword(email: email, password: password)
          .timeout(const Duration(seconds: 20));
      final User? u = cred.user;
      if (u == null) throw Exception('Login failed.');

      await u.reload(); // get the newest "emailVerified" value
      final User? fresh = _auth.currentUser;

      if (fresh == null || !fresh.emailVerified) {
        try {
          await fresh?.sendEmailVerification();
        } catch (e) {
          debugPrint('Could not resend verification: $e');
        }
        await _auth.signOut();
        user.value = null;
        _message(
          'Email not verified',
          'Please verify your email first. We sent you a new link.',
        );
        return false;
      }

      user.value = UserModel.fromFirebase(fresh);
      Get.offAll(() => const HomeScreen()); // go to dashboard
      return true;
    } on FirebaseAuthException catch (e) {
      _message('Login failed', authMessage(e));
      return false;
    } on TimeoutException {
      _message(
        'No connection',
        'Could not reach Firebase. Check your internet and try again.',
      );
      return false;
    } catch (e) {
      _message('Error', '$e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // ---------- FORGOT PASSWORD ----------
  // Returns null if the email was sent, otherwise an error text.
  Future<String?> sendResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      _message(
        'Email sent',
        'Password reset link sent. Please check your email.',
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return authMessage(e);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // ---------- LOGOUT ----------
  Future<void> logout() async {
    // Stop push for this phone while still logged in (so the next user does not get it)
    await PushService.instance.stop();
    await _auth.signOut();
    user.value = null;
    Get.offAll(() => const LoginScreen());
  }
}
