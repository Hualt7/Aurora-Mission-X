import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

/// Service for Firebase Authentication
class FirebaseAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  
  /// Stream of auth state changes
  static Stream<User?> get authStateChanges => _auth.authStateChanges();
  
  /// Get current user
  static User? get currentUser => _auth.currentUser;
  
  /// Check if user is signed in
  static bool get isSignedIn => _auth.currentUser != null;
  
  /// Get current user ID
  static String? get userId => _auth.currentUser?.uid;
  
  /// Get current user email
  static String? get userEmail => _auth.currentUser?.email;
  
  /// Sign in with email and password
  static Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ Signed in: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      print('❌ Sign in error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Unexpected sign in error: $e');
      throw Exception('Sign in failed: $e');
    }
  }
  
  /// Sign up with email and password
  static Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print('✅ Signed up: ${credential.user?.email}');
      return credential;
    } on FirebaseAuthException catch (e) {
      print('❌ Sign up error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Unexpected sign up error: $e');
      throw Exception('Sign up failed: $e');
    }
  }
  
  /// Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('✅ Signed out successfully');
    } catch (e) {
      print('❌ Sign out error: $e');
      throw Exception('Sign out failed: $e');
    }
  }
  
  /// Send password reset email
  static Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent to $email');
    } on FirebaseAuthException catch (e) {
      print('❌ Password reset error: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('❌ Unexpected password reset error: $e');
      throw Exception('Password reset failed: $e');
    }
  }
  
  /// Delete current user account
  static Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
      print('✅ Account deleted successfully');
    } catch (e) {
      print('❌ Delete account error: $e');
      throw Exception('Delete account failed: $e');
    }
  }
  
  /// Update user display name
  static Future<void> updateDisplayName(String displayName) async {
    try {
      await _auth.currentUser?.updateDisplayName(displayName);
      print('✅ Display name updated to: $displayName');
    } catch (e) {
      print('❌ Update display name error: $e');
      throw Exception('Update display name failed: $e');
    }
  }
  
  /// Handle Firebase Auth exceptions and return user-friendly messages
  static String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'requires-recent-login':
        return 'Please sign in again to continue.';
      default:
        return 'Authentication error: ${e.message ?? "Unknown error"}';
    }
  }
}

