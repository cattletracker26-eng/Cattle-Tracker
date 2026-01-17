import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Authentication service for Firebase
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign in with email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Check if email is verified
      if (!credential.user!.emailVerified) {
        // Send another verification email if not verified
        await credential.user!.sendEmailVerification();
        throw FirebaseAuthException(
          code: 'email-not-verified',
          message:
              'Please verify your email before logging in. A new verification email has been sent.',
        );
      }

      // Log the login activity
      await _logActivity(
        userId: credential.user!.uid,
        action: 'login',
        description: 'User logged in',
      );

      return credential;
    } catch (e) {
      rethrow;
    }
  }

  /// Sign up with email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String phone,
    required String role, // 'admin' or 'staff'
    String? profileImageBase64,
    String? displayName,
  }) async {
    try {
      debugPrint('DEBUG: Starting sign up for $email as $role');
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint('DEBUG: Auth user created: ${credential.user!.uid}');

      // Update display name if provided
      if (displayName != null) {
        await credential.user!.updateDisplayName(displayName);
        debugPrint('DEBUG: Display name updated');
      }

      // Create user document in Firestore with a timeout
      debugPrint('DEBUG: Attempting to create user document in Firestore...');
      await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .set({
            'uid': credential.user!.uid,
            'email': email,
            'phone': phone,
            'role': role,
            'profileImage': profileImageBase64,
            'displayName': displayName ?? email.split('@')[0],
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              debugPrint('DEBUG ERROR: Firestore set user document timed out');
              throw Exception(
                'Firestore connection timed out. Please check if Firestore is enabled in your Firebase Console.',
              );
            },
          );
      debugPrint('DEBUG: Firestore user document created');

      // Send email verification
      await credential.user!.sendEmailVerification();
      debugPrint('DEBUG: Verification email sent');

      // Log the signup activity
      await _logActivity(
        userId: credential.user!.uid,
        action: 'signup',
        description: 'User account created as $role',
      );

      return credential;
    } catch (e) {
      debugPrint('DEBUG ERROR in signUp: $e');
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    final userId = _auth.currentUser?.uid;

    if (userId != null) {
      await _logActivity(
        userId: userId,
        action: 'logout',
        description: 'User logged out',
      );
    }

    await _auth.signOut();
  }

  /// Reset password
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Log activity to Firestore
  Future<void> _logActivity({
    required String userId,
    required String action,
    required String description,
    String? cattleId,
  }) async {
    try {
      await _firestore
          .collection('activity_logs')
          .add({
            'userId': userId,
            'cattleId': cattleId,
            'action': action,
            'description': description,
            'timestamp': FieldValue.serverTimestamp(),
          })
          .timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('DEBUG ERROR in _logActivity: $e');
      // Don't rethrow here to prevent crashing the main flow for a log failure
    }
  }

  /// Get user profile from Firestore
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  /// Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);

    await _logActivity(
      userId: uid,
      action: 'profile_update',
      description: 'User profile updated',
    );
  }
}
