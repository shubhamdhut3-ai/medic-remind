# Firebase Authentication Setup Instructions

## Prerequisites
You need to set up a Firebase project first. Follow these steps:

## 1. Create Firebase Project
1. Go to the [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or "Create a project"
3. Enter project name: "medic-reminder" (or any name you prefer)
4. Follow the setup wizard (you can disable Google Analytics for now)

## 2. Add Android App to Firebase Project
1. In your Firebase project, click "Add app" and select Android
2. Enter your Android package name: `com.example.medic_reminder`
3. Download the `google-services.json` file
4. Replace the placeholder file at `android/app/google-services.json` with the real one

## 3. Enable Authentication
1. In Firebase Console, go to "Authentication" -> "Sign-in method"
2. Enable "Email/Password" sign-in method
3. Enable "Google" sign-in method
   - You'll need to set up OAuth 2.0 in Google Cloud Console
   - Add your app's SHA-1 fingerprint (get it by running `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`)

## 4. Update Firebase Configuration
Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase project values:
- Get these from Project Settings -> General -> Your apps
- Copy the config values for Android, iOS, and Web

## 5. Test the App
1. Open terminal in the project directory: `cd "c:\Mayur\shubham\flutter\2\medic_reminder"`
2. Run: `flutter pub get`
3. Run: `flutter run`

## 6. Features Implemented
- ✅ Email/Password Sign Up
- ✅ Email/Password Sign In  
- ✅ Google Sign In
- ✅ Password Reset
- ✅ Sign Out
- ✅ Authentication State Management
- ✅ Protected Routes
- ✅ Responsive UI
- ✅ Error Handling

## 7. Project Structure
```
lib/
├── main.dart                 # App entry point with Firebase initialization
├── firebase_options.dart     # Firebase configuration (needs real values)
├── services/
│   └── auth_service.dart     # Authentication service with all methods
├── screens/
│   ├── login_page.dart       # Login screen with email/Google auth
│   ├── signup_page.dart      # Registration screen  
│   └── home_page.dart        # Protected home screen
└── widgets/
    └── auth_wrapper.dart     # Handles authentication state routing
```

## 8. Security Notes
- The current `firebase_options.dart` contains placeholder values
- Replace with real Firebase config before production
- The `google-services.json` file also needs to be the real one from Firebase
- Consider using environment variables for sensitive config in production

## 9. Next Steps
After authentication works, you can:
- Add medication management features
- Implement medication reminders
- Add user profile management  
- Set up cloud database (Firestore)
- Add push notifications
- Implement data sync across devices

## 10. Troubleshooting
- If Google Sign-in doesn't work, check SHA-1 fingerprint is added to Firebase
- If build fails, make sure `google-services.json` is in `android/app/` directory
- If imports fail, run `flutter clean && flutter pub get`
- Enable Developer Mode on Windows for symlink support