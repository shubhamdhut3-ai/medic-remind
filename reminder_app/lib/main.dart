import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_redux/flutter_redux.dart';
import 'package:redux/redux.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'redux/app_state.dart';
import 'redux/reducers.dart';
import 'redux/actions.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/data_service.dart';
import 'widgets/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize timezone data
  tz.initializeTimeZones();
  
  // Initialize Firebase (with error handling for demo mode)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
  } catch (e) {
    print('Firebase initialization failed: $e. Running in demo mode.');
    // Firebase failed to initialize - app will run in demo mode
  }
  
  // Initialize notifications with proper error handling
  try {
    final notificationService = NotificationService();
    await notificationService.initialize();
    await notificationService.requestPermissions();
    print('Notification service initialized successfully');
  } catch (e) {
    print('Notification initialization failed: $e');
  }
  
  // Create Redux store
  final store = Store<AppState>(
    appReducer,
    initialState: AppState(),
  );
  
  runApp(MedicineReminderApp(store: store));
}

class MedicineReminderApp extends StatefulWidget {
  final Store<AppState> store;
  
  const MedicineReminderApp({super.key, required this.store});

  @override
  State<MedicineReminderApp> createState() => _MedicineReminderAppState();
}

class _MedicineReminderAppState extends State<MedicineReminderApp> {
  final AuthService _authService = AuthService();
  
  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }
  
  Future<void> _checkAuthState() async {
    try {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        widget.store.dispatch(LoginUserAction(user));
      }
      
      // Load taken medicines
      final takenMedicines = await DataService.loadTakenMedicines();
      widget.store.dispatch(SetTakenMedicinesAction(takenMedicines));
    } catch (e) {
      print('Error checking auth state: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => _authService,
      child: StoreProvider<AppState>(
        store: widget.store,
        child: MaterialApp(
          title: 'Medicine Reminder',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2196F3),
              brightness: Brightness.light,
            ),
            textTheme: GoogleFonts.poppinsTextTheme(),
            appBarTheme: AppBarTheme(
              centerTitle: false,
              titleTextStyle: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
              iconTheme: IconThemeData(color: Colors.grey[700]),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                textStyle: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            cardTheme: CardThemeData(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          home: const AuthWrapper(),
          routes: {
            '/login': (context) => const LoginScreen(),
            '/signup': (context) => const SignUpScreen(),
            '/home': (context) => const HomeScreen(),
          },
        ),
      ),
    );
  }
}
