import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart'; // Commented out until properly implemented
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';
import '../models/user.dart' as app_user;

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  // final GoogleSignIn _googleSignIn = GoogleSignIn(
  //   scopes: ['email', 'profile'],
  // );
  static const String _userKey = 'user';
  static const String _demoMode = 'demo_mode';

  // Demo credentials
  static const String demoEmail = 'demo@example.com';
  static const String demoPassword = 'demo123';

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user as app user model
  Future<app_user.User?> getCurrentUser() async {
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        return app_user.User.fromFirebase(firebaseUser);
      }

      // Check for demo mode
      final prefs = await SharedPreferences.getInstance();
      final isDemoMode = prefs.getBool(_demoMode) ?? false;
      if (isDemoMode) {
        final userJson = prefs.getString(_userKey);
        if (userJson != null) {
          return app_user.User.fromJson(json.decode(userJson));
        }
      }
    } catch (e) {
      print('Error getting current user: $e');
    }
    return null;
  }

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
  Future<app_user.User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      // Check for demo mode first
      if (email == demoEmail && password == demoPassword) {
        return await _signInDemoMode();
      }

      // Try Firebase auth
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      notifyListeners();
      
      if (credential.user != null) {
        return app_user.User.fromFirebase(credential.user!);
      }
    } on FirebaseAuthException catch (e) {
      // If Firebase fails, try demo mode
      if (email == demoEmail && password == demoPassword) {
        return await _signInDemoMode();
      }
      throw _handleAuthException(e);
    } catch (e) {
      // If any other error occurs and it's demo credentials, use demo mode
      if (email == demoEmail && password == demoPassword) {
        return await _signInDemoMode();
      }
      throw 'An error occurred during sign in: $e';
    }
    return null;
  }

  // Create user with email and password
  Future<app_user.User?> createUserWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      notifyListeners();
      
      if (credential.user != null) {
        return app_user.User.fromFirebase(credential.user!);
      }
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred during sign up: $e';
    }
    return null;
  }

  // Sign in with Google
  Future<UserCredential?> signInWithGoogle() async {
    // Google sign-in is not fully implemented yet
    throw 'Google Sign-In is not available in this version. Please use email/password authentication.';
    
    /* TODO: Implement Google Sign-In
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Once signed in, return the UserCredential  
      final userCredential = await _auth.signInWithCredential(credential);
      notifyListeners();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred during Google sign-in: $e';
    }
    */
  }

  // Demo mode sign in
  Future<app_user.User?> _signInDemoMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final demoUser = app_user.User(
        uid: 'demo_user_123',
        email: demoEmail,
        displayName: 'Demo User',
      );

      await prefs.setBool(_demoMode, true);
      await prefs.setString(_userKey, json.encode(demoUser.toJson()));

      notifyListeners();
      return demoUser;
    } catch (e) {
      throw 'Error in demo mode: $e';
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        // _googleSignIn.signOut(), // Commented out until Google Sign-In is properly implemented
      ]);
      
      // Clear demo mode
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_demoMode);
      await prefs.remove(_userKey);
      
      notifyListeners();
    } catch (e) {
      print('Error signing out: $e');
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