# Smart Class Check-in & Learning Reflection App

A Flutter mobile application for students to check in to class using GPS location and QR code scanning, with learning reflection capabilities.

## Features ✨

- **Class Check-in**: Record GPS location, scan QR code, and fill pre-class reflection form
- **Learning Reflection**: Capture what students learned and provide feedback after class
- **Local Storage**: SQLite database for offline data persistence
- **Session History**: View all past check-in and check-out sessions
- **Mood Tracking**: 5-point mood scale (Very Negative to Very Positive)
- **GPS Integration**: Automatic location capture for classroom verification
- **QR Code Scanning**: Verify classroom attendance via QR code

## Project Structure 📁

```
smart_checkin_app/
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/
│   │   └── session_record.dart      # Data models (CheckInRecord, CheckOutRecord)
│   ├── screens/
│   │   ├── home_screen.dart         # Home/Dashboard screen
│   │   ├── check_in_screen.dart     # Pre-class check-in form
│   │   ├── finish_class_screen.dart # Post-class check-out form
│   │   ├── session_history_screen.dart # View past sessions
│   │   └── session_detail_screen.dart  # Session details view
│   ├── services/
│   │   ├── database_service.dart    # SQLite database operations
│   │   └── location_service.dart    # GPS location services
│   └── widgets/
│       ├── mood_selector.dart       # Mood rating widget
│       └── qr_scanner_widget.dart   # QR code scanner widget
├── pubspec.yaml                     # Dependencies
└── README.md                        # This file
```

## Tech Stack 🛠️

| Component | Technology | Version |
|-----------|-----------|---------|
| **Frontend** | Flutter | 3.0+ |
| **Language** | Dart | 3.0+ |
| **Local Storage** | SQLite | 2.3.0 |
| **GPS** | geolocator | 11.0.0 |
| **QR Scanning** | qr_code_scanner / mobile_scanner | Latest |
| **State Management** | Provider | 6.1.0 |

## Setup Instructions 🚀

### Prerequisites

- **Flutter SDK**: Version 3.0 or higher
- **Dart SDK**: Version 3.0 or higher
- **Android Studio** or **Xcode** (for iOS)
- **Git**

### Installation Steps

1. **Clone the repository** (if applicable)
   ```bash
   cd smart_checkin_app
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure permissions** (important!)

   **For Android** (`android/app/src/main/AndroidManifest.xml`):
   ```xml
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
   <uses-permission android:name="android.permission.CAMERA" />
   ```

   **For iOS** (`ios/Runner/Info.plist`):
   ```xml
   <key>NSLocationWhenInUseUsageDescription</key>
   <string>This app needs location access for classroom check-in</string>
   <key>NSCameraUsageDescription</key>
   <string>This app needs camera access to scan QR codes</string>
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

   Or for specific platform:
   ```bash
   flutter run -d android
   flutter run -d ios
   ```

## How to Use 📱

### Check-in Workflow

1. **Open App** → Tap "Start Class Check-in"
2. **Enter Student ID** → Default is STU001
3. **Get GPS Location** → Tap "Get Location" to capture classroom coordinates
4. **Scan QR Code** → Tap "Scan QR Code" or enter manually
5. **Fill Reflection Form**:
   - Previous class topic
   - Expected today's topic
   - Pre-class mood (1-5)
6. **Submit** → Check-in saved to local database

### Check-out Workflow

1. **After class** → Automatically navigates to Finish Class screen
2. **Get GPS Location** → Capture final location
3. **Scan QR Code Again** → Verify you're still in classroom
4. **Fill Post-class Form**:
   - What you learned
   - Class/instructor feedback
5. **Submit** → Session marked as completed

### View History

1. **Home Screen** → Tap "View Session History"
2. **Browse Sessions** → Tap session for detailed view
3. **Session Details** → View all check-in and check-out data

## Database Schema 🗄️

### check_in table
```sql
CREATE TABLE check_in (
  checkInId TEXT PRIMARY KEY,
  studentId TEXT NOT NULL,
  checkInTimestamp TEXT NOT NULL,
  gpsLatitude REAL NOT NULL,
  gpsLongitude REAL NOT NULL,
  qrCodeData TEXT NOT NULL,
  previousTopic TEXT NOT NULL,
  expectedTopic TEXT NOT NULL,
  preMood INTEGER NOT NULL,
  syncedToFirebase INTEGER DEFAULT 0
)
```

### check_out table
```sql
CREATE TABLE check_out (
  checkOutId TEXT PRIMARY KEY,
  checkInId TEXT NOT NULL,
  checkOutTimestamp TEXT NOT NULL,
  gpsLatitude REAL NOT NULL,
  gpsLongitude REAL NOT NULL,
  qrCodeData TEXT NOT NULL,
  learnedTopics TEXT NOT NULL,
  classFeedback TEXT NOT NULL,
  syncedToFirebase INTEGER DEFAULT 0,
  FOREIGN KEY (checkInId) REFERENCES check_in(checkInId)
)
```

## Permission Handling ⚙️

The app requests permissions at runtime:

- **Location Permission**: Required for GPS check-in
- **Camera Permission**: Required for QR code scanning

Users will see permission dialogs on first use.

## Data Storage 💾

- **Local Storage**: All data stored in SQLite database locally
- **Database File Location**: 
  - Android: `/data/data/com.example.smart_checkin_app/databases/smart_checkin.db`
  - iOS: Application Documents directory

## Firebase Integration (Future) 🔥

The app is designed to support Firebase integration for:

- Cloud data sync
- User authentication
- Real-time analytics
- Attendance reporting

Currently, data is stored locally only.

## Build and Release 📦

### Debug Build
```bash
flutter build apk --debug
flutter build ios --debug
```

### Release Build
```bash
flutter build apk --release
flutter build ios --release
```

## Testing ✅

Test scenarios:

1. **Check-in without location** → Should show error
2. **Check-in without QR code** → Should show error
3. **Multiple sessions** → Should appear in history
4. **Session details** → Should show all captured data
5. **Offline usage** → Should work without internet

## Troubleshooting 🔧

### Location not captured
- Check if location services are enabled on device
- Grant the app location permission
- Try "Refresh Location" button

### QR Code not scanning
- Ensure camera permission is granted
- Try manual entry ("Or enter QR code manually")
- In MVP, manual entry is supported

### Database errors
- Clear app data and reinstall
- Check device storage availability

## Future Enhancements 🎯

- [ ] Firebase Realtime Database integration
- [ ] Firebase Authentication
- [ ] Instructor dashboard
- [ ] Advanced analytics
- [ ] Multi-language support
- [ ] Real QR code camera integration
- [ ] Attendance export (PDF/CSV)
- [ ] Notification system

## Performance Notes 📊

- **Database**: Optimized for <100 sessions
- **Location**: Uses 10-second timeout with best accuracy
- **UI**: Responsive with proper loading states

## Security Considerations 🔒

- Local data only (no network transmission in MVP)
- Student IDs not encrypted (MVP version)
- GPS data stored plaintext locally

**For production**: Implement proper encryption and secure authentication.

## Development Notes 👨‍💻

### Key Libraries Used

1. **sqflite**: Local database
2. **geolocator**: GPS location
3. **uuid**: Unique ID generation
4. **intl**: Date formatting
5. **provider**: State management preparation

### Code Style

- Follows Dart conventions
- Material Design 3 UI
- Proper error handling
- Widget composition best practices

## File Sizes 📏

- Debug APK: ~50-80 MB
- Release APK: ~20-30 MB

## License 📄

This is a university exam project.

## Support & Questions ❓

For questions about the app functionality or technical issues, refer to:

- Exam requirements: `PRD-SmartClassCheckIN&LearningReflection.md`
- Dart Documentation: https://dart.dev
- Flutter Documentation: https://flutter.dev
- SQLite: https://www.sqlite.org/

---

**Created**: March 2026  
**Version**: 1.0.0  
**Status**: MVP for midterm exam
