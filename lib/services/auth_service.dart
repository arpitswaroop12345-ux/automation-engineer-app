import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Google and phone (OTP) sign-in through Firebase Authentication.
/// The same Firebase user is shared by the phone, PC and web apps.
class AuthService {
  AuthService._();

  /// False until Firebase.initializeApp succeeds (no firebase_options yet = demo mode).
  static bool firebaseReady = false;

  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static Stream<User?> authChanges() => _auth.authStateChanges();
  static User? get currentUser => firebaseReady ? _auth.currentUser : null;

  /// The content admin (must match isAdmin() in firestore.rules).
  static const adminEmail = 'arpitswaroop12345@gmail.com';
  static bool get isAdmin {
    final u = currentUser;
    return u != null && u.email == adminEmail && u.emailVerified;
  }

  static Future<void>? _googleInit;

  // ---------- Google ----------
  static Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      await _auth.signInWithPopup(GoogleAuthProvider());
      return;
    }
    final google = GoogleSignIn.instance;
    await (_googleInit ??= google.initialize());
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) throw const AuthFailure('Google did not return a sign-in token. Try again.');
    await _auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
  }

  // ---------- Phone ----------
  /// Sends an OTP to [phoneNumber] (E.164, e.g. +919876543210).
  /// Completes with a [PhonePending] to confirm the code, or with null when
  /// Android verified the number automatically and the user is already signed in.
  static Future<PhonePending?> sendOtp(String phoneNumber) async {
    if (kIsWeb) {
      final result = await _auth.signInWithPhoneNumber(phoneNumber);
      return PhonePending._web(phoneNumber, result);
    }
    final done = Completer<PhonePending?>();
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) async {
        // Android auto-read the SMS: sign straight in.
        await _auth.signInWithCredential(credential);
        if (!done.isCompleted) done.complete(null);
      },
      verificationFailed: (e) {
        if (!done.isCompleted) done.completeError(AuthFailure.from(e));
      },
      codeSent: (verificationId, resendToken) {
        if (!done.isCompleted) done.complete(PhonePending._native(phoneNumber, verificationId));
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return done.future;
  }

  static Future<void> signOut() async {
    if (!firebaseReady) return;
    if (!kIsWeb) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {/* not signed in with Google */}
    }
    await _auth.signOut();
  }
}

/// An OTP that was sent and is waiting for the user to type it.
class PhonePending {
  PhonePending._native(this.phoneNumber, String this._verificationId) : _web = null;
  PhonePending._web(this.phoneNumber, ConfirmationResult this._web) : _verificationId = null;

  final String phoneNumber;
  final String? _verificationId;
  final ConfirmationResult? _web;

  Future<void> confirm(String code) async {
    try {
      if (_web != null) {
        await _web.confirm(code);
      } else {
        final credential = PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: code);
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (e) {
      throw AuthFailure.from(e);
    }
  }
}

/// A sign-in error with a message fit to show the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  factory AuthFailure.from(Object e) {
    if (e is AuthFailure) return e;
    if (e is GoogleSignInException) {
      return e.code == GoogleSignInExceptionCode.canceled
          ? const AuthFailure('Sign-in was cancelled.')
          : AuthFailure('Google sign-in failed: ${e.description ?? e.code.name}');
    }
    if (e is FirebaseAuthException) {
      return AuthFailure(switch (e.code) {
        'invalid-phone-number' => 'That phone number doesn\'t look right.',
        'invalid-verification-code' => 'That code is wrong. Check the SMS and try again.',
        'session-expired' => 'The code expired. Send a new one.',
        'too-many-requests' => 'Too many attempts. Wait a few minutes and try again.',
        'network-request-failed' => 'No internet connection.',
        'popup-closed-by-user' => 'Sign-in was cancelled.',
        'operation-not-allowed' => 'This sign-in method is not turned on in Firebase yet.',
        'app-not-authorized' || 'missing-client-identifier' => 'This app isn\'t registered with Firebase yet (add its SHA-1).',
        _ => e.message ?? 'Sign-in failed (${e.code}).',
      });
    }
    return AuthFailure('Sign-in failed: $e');
  }

  @override
  String toString() => message;
}
