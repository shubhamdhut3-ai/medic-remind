# Medicine Reminder App

A simple Flutter application that allows users to set medicine reminders with datetime scheduling using local notifications.

## Features

- 📱 **Simple Interface**: Clean and intuitive user interface for easy navigation
- ⏰ **DateTime Picker**: Select specific date and time for medicine reminders
- 🔔 **Local Notifications**: Receive push notifications even when the app is closed
- 📋 **Reminder List**: View all active reminders with medicine name and scheduled time
- ❌ **Easy Management**: Delete reminders with a simple tap

## How to Use

1. **Add a Reminder**:
   - Enter the medicine name in the text field
   - Tap "Select Date & Time" to choose when you want to be reminded
   - Tap "Set Reminder" to schedule the notification

2. **View Reminders**:
   - All active reminders are displayed in the list below
   - Each reminder shows the medicine name and scheduled date/time

3. **Delete Reminders**:
   - Tap the red delete icon next to any reminder to cancel it

## Technical Details

### Dependencies Used
- `flutter_local_notifications`: For scheduling and displaying notifications
- `timezone`: For handling timezone-aware scheduling

### Permissions
The app requires the following Android permissions:
- `RECEIVE_BOOT_COMPLETED`: To restore reminders after device reboot
- `VIBRATE`: To vibrate the device when notification is shown
- `WAKE_LOCK`: To wake up the device for notifications
- `SCHEDULE_EXACT_ALARM`: To schedule exact notifications on newer Android versions

## Setup Instructions

1. Clone the repository
2. Run `flutter pub get` to install dependencies
3. For Android: The app automatically configures the necessary permissions
4. Run `flutter run` to launch the app

## Notes

- Notifications will only work on physical devices, not on emulators
- Make sure to allow notification permissions when prompted
- The app uses the device's local timezone for scheduling

## Screenshots

The app features:
- A clean input form for adding new reminders
- A date/time picker interface
- A list view of all scheduled reminders
- Material Design 3 theming

## Getting Started with Flutter

If this is your first Flutter project:
- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)
- [Flutter Documentation](https://docs.flutter.dev/)
