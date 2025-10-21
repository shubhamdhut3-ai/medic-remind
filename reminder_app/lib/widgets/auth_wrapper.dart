import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_redux/flutter_redux.dart';
import '../services/auth_service.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../redux/app_state.dart';
import '../redux/actions.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  void _syncAuthState(BuildContext context, store) async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = await authService.getCurrentUser();
    if (user != null) {
      store.dispatch(LoginUserAction(user));
    } else {
      store.dispatch(LogoutUserAction());
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: Provider.of<AuthService>(context).authStateChanges,
      builder: (context, snapshot) {
        // Handle connection errors (e.g., Firebase not configured)
        if (snapshot.hasError) {
          print('Auth stream error: ${snapshot.error}');
          // Show login page even if Firebase fails
          return const LoginScreen();
        }

        // Show loading spinner while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Sync auth state with Redux store
        return StoreConnector<AppState, void>(
          converter: (store) => null,
          onInit: (store) {
            _syncAuthState(context, store);
          },
          builder: (context, _) {
            // If user is logged in, show home page, otherwise show login page
            if (snapshot.hasData && snapshot.data != null) {
              return const HomeScreen();
            } else {
              return const LoginScreen();
            }
          },
        );
      },
    );
  }
}