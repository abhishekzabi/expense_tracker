# Setup Guide

## Quick Start

1. **Install Flutter Dependencies:**
   ```bash
   flutter pub get
   ```

2. **Add Onboarding Images (Optional):**
   - Create or add onboarding images to:
     - `assets/onboarding/onboarding1.png`
     - `assets/onboarding/onboarding2.png`
     - `assets/onboarding/onboarding3.png`
   - If images are not available, the app will show placeholder icons

3. **Run the Application:**
   ```bash
   flutter run
   ```

## Android Configuration

### Notifications
The app uses `flutter_local_notifications` which should work out of the box. For Android 13+, notification permissions are requested automatically.

### Minimum SDK
Ensure your `android/app/build.gradle` has:
```gradle
minSdkVersion 21
```

## iOS Configuration

### Notifications
Add to `ios/Runner/Info.plist`:
```xml
<key>UIBackgroundModes</key>
<array>
    <string>remote-notification</string>
</array>
```

## Testing the App

### 1. First Launch
- App shows onboarding screens (3 pages)
- Swipe through or click "Get Started"

### 2. Authentication
- Enter phone number (e.g., `+919876543210`)
- OTP will be displayed on screen for testing
- Enter the displayed OTP
- If new user, enter a nickname

### 3. Using the App
- **Add Category:** Go to Categories tab → Click + button
- **Add Transaction:** Click "Add Transaction" → Fill form → Submit
- **View Transactions:** Home screen shows recent 10, or go to Transactions tab
- **Sync Data:** Click sync icon in app bar

### 4. Budget Alerts
- Default budget limit: ₹1000/month
- When monthly expenses exceed limit, notification appears
- Test by adding multiple debit transactions totaling > ₹1000

## API Testing

The app connects to: `https://appskilltest.zybotech.in`

### Test Credentials
Use the Postman collection provided in the task description to test API endpoints independently.

## Troubleshooting

### Database Issues
- Database is created automatically on first run
- If issues occur, uninstall and reinstall the app

### Sync Issues
- Ensure device has internet connection
- Check API base URL is accessible
- Verify authentication token is valid

### Notification Issues
- Android: Check app notification permissions in device settings
- iOS: Ensure background modes are enabled

## Project Structure Overview

- **Models:** `lib/data/models/` - Category and Transaction models
- **BLoCs:** `lib/bloc/` - State management
- **Screens:** `lib/presentation/screens/` - UI screens
- **API:** `lib/core/api/` - API service layer
- **Database:** `lib/core/database/` - SQLite helper

## Next Steps

1. Test all features end-to-end
2. Add onboarding images if available
3. Customize UI colors/themes if needed
4. Test sync functionality with actual API

