import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user.dart';

class AuthService {
  firebase_auth.FirebaseAuth? _firebaseAuth;
  static const String _userKey = 'user';
  static const String _demoMode = 'demo_mode';

  AuthService() {
    try {
      _firebaseAuth = firebase_auth.FirebaseAuth.instance;
    } catch (e) {
      print('Firebase Auth not available: $e');
      _firebaseAuth = null;
    }
  }

  // Demo credentials
  static const String demoEmail = 'demo@example.com';
  static const String demoPassword = 'demo123';

  Stream<User?> get authStateChanges {
    if (_firebaseAuth != null) {
      return _firebaseAuth!.authStateChanges().map((firebaseUser) {
        if (firebaseUser != null) {
          return User.fromFirebase(firebaseUser);
        }
        return null;
      });
    } else {
      // Return empty stream for demo mode
      return Stream.empty();
    }
  }

  Future<User?> getCurrentUser() async {
    try {
      if (_firebaseAuth != null) {
        final firebaseUser = _firebaseAuth!.currentUser;
        if (firebaseUser != null) {
          return User.fromFirebase(firebaseUser);
        }
      }

      // Check for demo mode
      final prefs = await SharedPreferences.getInstance();
      final isDemoMode = prefs.getBool(_demoMode) ?? false;
      if (isDemoMode) {
        final userJson = prefs.getString(_userKey);
        if (userJson != null) {
          return User.fromJson(json.decode(userJson));
        }
      }
    } catch (e) {
      print('Error getting current user: $e');
    }
    return null;
  }

  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      // Check for demo mode first
      if (email == demoEmail && password == demoPassword) {
        return await _signInDemoMode();
      }

      // Try Firebase auth if available
      if (_firebaseAuth != null) {
        final credential = await _firebaseAuth!.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        if (credential.user != null) {
          return User.fromFirebase(credential.user!);
        }
      } else {
        // Firebase not available, check if demo credentials
        if (email == demoEmail && password == demoPassword) {
          return await _signInDemoMode();
        }
        throw 'Firebase not available. Use demo credentials: $demoEmail / $demoPassword';
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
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

  Future<User?> createUserWithEmailAndPassword(String email, String password) async {
    try {
      if (_firebaseAuth != null) {
        final credential = await _firebaseAuth!.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        if (credential.user != null) {
          return User.fromFirebase(credential.user!);
        }
      } else {
        throw 'Firebase not available. Use demo credentials: $demoEmail / $demoPassword';
      }
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw 'An error occurred during sign up: $e';
    }
    return null;
  }

  Future<User?> _signInDemoMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final demoUser = User(
        uid: 'demo_user_123',
        email: demoEmail,
        displayName: 'Demo User',
      );

      await prefs.setBool(_demoMode, true);
      await prefs.setString(_userKey, json.encode(demoUser.toJson()));

      return demoUser;
    } catch (e) {
      throw 'Error in demo mode: $e';
    }
  }

  Future<void> signOut() async {
    try {
      if (_firebaseAuth != null) {
        await _firebaseAuth!.signOut();
      }
      
      // Clear demo mode
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_demoMode);
      await prefs.remove(_userKey);
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  String _handleAuthException(firebase_auth.FirebaseAuthException e) {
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
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}