import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Stream to listen to auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Current User
  User? get currentUser => _auth.currentUser;

  // Login
  Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Auth Error: ${e.code}');
      rethrow;
    }
  }

  // Check Password
  // Returns null if password is correct, otherwise returns error message
  Future<String?> checkPassword(String password) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return 'User not logged in';
      if (user.email == null) return 'User has no email';

      // Workaround: reauthenticateWithCredential causing Pigeon cast error on some devices.
      // Using signInWithEmailAndPassword instead to verify credentials.
      await _auth.signInWithEmailAndPassword(
        email: user.email!,
        password: password,
      );

      return null; // Success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        return 'Password salah';
      } else if (e.code == 'user-mismatch') {
        return 'User mismatch';
      } else if (e.code == 'user-not-found') {
        return 'User not found';
      } else if (e.code == 'invalid-credential') {
        return 'Credential invalid';
      }
      return 'Auth Error: ${e.message}';
    } catch (e) {
      // CRITICAL WORKAROUND:
      // If the password is CORRECT, Firebase tries to return a User object.
      // On some versions, this triggers a Pigeon CastError: "type 'list<object>' is not a subtype of type 'pigeonUserDetails?'".
      // If the password was WRONG, it would have thrown FirebaseAuthException ('wrong-password') above.
      // Therefore, if we catch this specific TypeError, it means the password was actually CORRECT.
      if (e.toString().toLowerCase().contains('pigeonuserdetails') ||
          e.toString().toLowerCase().contains('subtype of type')) {
        return null; // Treat as Success
      }
      return 'Error: $e';
    }
  }

  // Logout
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
