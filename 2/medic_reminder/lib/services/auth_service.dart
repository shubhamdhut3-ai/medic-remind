import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign up with email and password
  Future<UserCredential?> signUpWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return credential;
    } catch (e) {
      if (e is FirebaseAuthException) {
        throw _handleAuthException(e);
      } else {
        throw 'An error occurred during sign up: $e';
      }
    }
  }

  // Sign in with email and password
  Future<UserCredential?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      notifyListeners();
      return credential;
    } catch (e) {
      if (e is FirebaseAuthException) {
        throw _handleAuthException(e);
      } else {
        throw 'An error occurred during sign in: $e';
      }
    }
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    // Google sign-in is not implemented yet
    return null;
    // try {
    //   // Trigger the authentication flow
    //   final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    //   if (googleUser == null) {
    //     // User cancelled the sign-in
    //     return null;
    //   }

    //   // Obtain the auth details from the request
    //   final GoogleSignInAuthentication googleAuth =
    //       await googleUser.authentication;

    //   // Create a new credential
    //   final credential = GoogleAuthProvider.credential(
    //     accessToken: googleAuth.accessToken,
    //     idToken: googleAuth.idToken,
    //   );

    //   // Once signed in, return the UserCredential
    //   final userCredential = await _auth.signInWithCredential(credential);
    //   notifyListeners();
    //   return userCredential;
    // } on FirebaseAuthException catch (e) {
    //   throw _handleAuthException(e);
    // } catch (e) {
    //   throw 'An error occurred during Google sign-in: $e';
    // }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        // _googleSignIn.signOut(),
      ]);
      notifyListeners();
    } catch (e) {
      throw 'An error occurred during sign-out: $e';
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      if (e is FirebaseAuthException) {
        throw _handleAuthException(e);
      } else {
        throw 'An error occurred during password reset: $e';
      }
    }
  }

  // Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'email-already-in-use':
        return 'The account already exists for that email.';
      case 'user-not-found':
        return 'No user found for that email.';
      case 'wrong-password':
        return 'Wrong password provided for that user.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This user account has been disabled.';
      case 'too-many-requests':
        return 'Too many requests. Try again later.';
      case 'operation-not-allowed':
        return 'Signing in with Email and Password is not enabled.';
      case 'invalid-credential':
        return 'The provided credentials are invalid.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return 'An error occurred: ${e.message ?? e.code}';
    }
  }
}