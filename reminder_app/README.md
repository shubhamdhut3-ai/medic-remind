# Medicine Reminder App 💊

A comprehensive Flutter application for managing medicine reminders with authentication, notifications, and a beautiful user interface.

## ✨ Features

### **Authentication System**
- ✅ Email/password login and signup with Firebase
- ✅ Demo mode for easy testing (`demo@example.com` / `demo123`)
- ✅ Redux state management for user sessions
- ✅ Conditional navigation based on auth state

### **Medicine Management**
- ✅ Beautiful color-coded medicine cards
- ✅ Complete CRUD operations (Create, Read, Delete)
- ✅ Detailed medicine information (name, dosage, frequency, instructions)
- ✅ Multiple reminder times per medicine
- ✅ Sample data for demonstration

### **Smart Reminder System**
- ✅ Time-based notification scheduling
- ✅ Permission management for notifications
- ✅ Next reminder calculation and display
- ✅ Toggle individual reminders on/off
- ✅ Mark medications as taken functionality

### **User Interface**
- ✅ Responsive mobile-first design
- ✅ Bottom tab navigation with conditional rendering
- ✅ Modal for adding new medicines
- ✅ Color picker for medicine categorization
- ✅ Professional profile screen with logout

### **Technical Implementation**
- ✅ Redux state management
- ✅ Firebase integration with demo fallback
- ✅ Flutter Local Notifications for reminders
- ✅ Comprehensive error handling

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Android Studio / VS Code with Flutter extensions
- A physical device or emulator for testing

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd reminder_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Demo Mode

The app includes a demo mode that works without Firebase configuration:

- **Email:** `demo@example.com`
- **Password:** `demo123`

Simply use these credentials to log in and explore all features!

## 📱 App Structure

```
lib/
├── main.dart                 # App entry point and theme configuration
├── models/                   # Data models
│   ├── user.dart            # User model
│   ├── medicine.dart        # Medicine model
│   └── reminder_notification.dart
├── redux/                   # State management
│   ├── app_state.dart       # Application state
│   ├── actions.dart         # Redux actions
│   └── reducers.dart        # Redux reducers
├── screens/                 # UI screens
│   ├── login_screen.dart    # Authentication
│   ├── signup_screen.dart   # User registration
│   ├── home_screen.dart     # Main navigation
│   ├── medicines_screen.dart # Medicine management
│   ├── reminders_screen.dart # Upcoming reminders
│   └── profile_screen.dart  # User profile
├── widgets/                 # Reusable widgets
│   ├── medicine_card.dart   # Medicine display card
│   └── add_medicine_modal.dart # Add medicine form
└── services/               # Business logic
    ├── auth_service.dart   # Authentication service
    ├── notification_service.dart # Notification management
    └── data_service.dart   # Local data storage
```

## 🎨 Design Features

### Color Coding
- Each medicine can be assigned a unique color for easy identification
- Color-coded notification badges and reminder cards
- Consistent color theming throughout the app

### Responsive Design
- Optimized for mobile screens
- Touch-friendly interface elements
- Intuitive navigation patterns

### Material Design 3
- Modern Material Design components
- Consistent elevation and shadows
- Beautiful animations and transitions

## 🔧 Configuration

### Firebase Setup (Optional)
To use full Firebase authentication instead of demo mode:

1. Create a Firebase project
2. Add your Android/iOS app to the project
3. Download `google-services.json` (Android) or `GoogleService-Info.plist` (iOS)
4. Place the files in the appropriate directories
5. Follow Firebase documentation for Flutter setup

### Notifications
The app uses Flutter Local Notifications for medicine reminders:
- Requests notification permissions on first launch
- Schedules recurring notifications based on medicine times
- Handles notification taps and user interactions

## 📋 Usage

### Adding a Medicine

1. Tap the **+** button on the Medicines screen
2. Fill in the medicine details:
   - Name (required)
   - Dosage (required)
   - Frequency (required)
   - Instructions (optional)
3. Select a color for easy identification
4. Add one or more reminder times
5. Tap **Add Medicine** to save

### Managing Reminders

1. Navigate to the **Reminders** tab
2. View upcoming medication reminders
3. Tap **Mark as Taken** when you take a medicine
4. Reminders are automatically rescheduled for the next occurrence

### Profile Management

1. Visit the **Profile** tab
2. View your account information
3. Access app settings and help
4. Sign out when needed

## 🛠️ Technical Details

### State Management
- **Redux Pattern:** Predictable state management
- **Actions & Reducers:** Clean separation of concerns
- **Immutable State:** Reliable state updates

### Data Persistence
- **SharedPreferences:** Local storage for medicines and user data
- **JSON Serialization:** Efficient data encoding/decoding
- **Error Handling:** Graceful handling of storage errors

### Notifications
- **Time-based Scheduling:** Accurate reminder timing
- **Cross-platform Support:** Works on Android and iOS
- **Permission Management:** Proper notification permissions

## 🔍 Testing

The app includes comprehensive error handling and fallback mechanisms:

- **Network Failures:** Graceful degradation to demo mode
- **Permission Denials:** Clear user messaging and alternatives
- **Invalid Data:** Input validation and error messages

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

For support or questions:
- **Email:** support@medicinereminder.com
- **Issues:** Create a GitHub issue
- **Documentation:** Check the in-app help section

---

**Built with ❤️ using Flutter**
