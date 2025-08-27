# Usher Check-In Mobile App

A Flutter mobile application for ushers to check-in event guests by scanning QR codes. This app integrates with the VEMS (Validity Event Management System) backend.

## Features

### ✅ Core Features
- **JWT Authentication**: Secure login for ushers, organizers, and admins
- **QR Code Scanning**: High-speed, accurate QR code scanning with auto-focus
- **Automatic Check-in**: Instant check-in without confirmation dialog
- **Offline Support**: Queue check-ins when offline, sync when connected
- **Real-time Updates**: Live sync with the admin dashboard
- **Event Management**: View and select assigned events
- **Statistics Dashboard**: Track check-in progress and stats

### 🎯 UX Features
- **Simplified Check-in Process**: Scan → Auto Check-in → Continue
- **Visual/Audio Feedback**: Success/error sounds and vibrations
- **Beautiful UI**: Material Design 3 with dark/light theme support
- **Performance Optimized**: Smooth animations and fast responses
- **Error Handling**: Graceful error handling with user-friendly messages

### 📱 Mobile Features
- **Camera Integration**: Native camera access with torch support
- **Biometric Auth**: Fingerprint/Face ID support (optional)
- **Push Notifications**: Event assignments and sync notifications
- **Background Sync**: Automatic sync when app returns to foreground
- **Battery Optimized**: Efficient battery usage during scanning

## Screenshots

| Login Screen | Dashboard | QR Scanner | Check-in Result |
|--------------|-----------|------------|-----------------|
| ![Login](docs/screenshots/login.png) | ![Dashboard](docs/screenshots/dashboard.png) | ![Scanner](docs/screenshots/scanner.png) | ![Result](docs/screenshots/result.png) |

## Getting Started

### Prerequisites

- **Flutter**: Version 3.0.0 or higher
- **Dart**: Version 3.0.0 or higher
- **Android Studio** or **Xcode** for device testing
- **VEMS Backend**: Running backend API

### Installation

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd usher_checkin_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**:
   Edit `lib/services/api_service.dart`:
   ```dart
   static const String baseUrl = 'https://your-backend-url.com/api';
   ```

4. **Add sound assets** (optional):
   ```
   assets/sounds/
   ├── success.mp3
   └── error.mp3
   ```

5. **Generate launcher icons**:
   ```bash
   flutter pub run flutter_launcher_icons:main
   ```

### Running the App

#### Development
```bash
# Run on connected device
flutter run

# Run in debug mode
flutter run --debug

# Run with hot reload
flutter run --hot
```

#### Production Build
```bash
# Android APK
flutter build apk --release

# Android AAB (for Play Store)
flutter build appbundle --release

# iOS (requires Xcode)
flutter build ios --release
```

### Configuration

#### API Configuration
Update the base URL in `lib/services/api_service.dart`:
```dart
class ApiService {
  static const String baseUrl = 'http://your-backend-url.com/api';
  // ...
}
```

#### App Configuration
Modify `pubspec.yaml` for app metadata:
```yaml
name: usher_checkin_app
description: QR Code scanner for event ushers
version: 1.0.0+1
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── user.dart
│   ├── event.dart
│   └── attendee.dart
├── providers/                # State management
│   ├── auth_provider.dart
│   ├── event_provider.dart
│   └── checkin_provider.dart
├── screens/                  # App screens
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   └── scanner_screen.dart
├── widgets/                  # Reusable components
│   ├── event_card.dart
│   ├── stats_card.dart
│   ├── check_in_result_widget.dart
│   └── scan_overlay_widget.dart
├── services/                 # External services
│   ├── api_service.dart
│   └── storage_service.dart
└── utils/                    # Utilities
    └── app_theme.dart
```

## API Integration

### Authentication Endpoints
```dart
POST /api/auth/login
GET  /api/auth/me
POST /api/auth/logout
```

### Event Endpoints
```dart
GET  /api/usher/events
GET  /api/events/{id}/attendees
```

### Check-in Endpoints
```dart
POST /api/events/{event}/attendees/{attendee}/check-in
POST /api/events/{event}/check-in-by-qr
POST /api/check-ins/batch
```

## User Flow

### 1. Authentication
1. **App Launch** → Splash screen with loading
2. **Auto-login** → Check stored credentials
3. **Login Screen** → Email/password authentication
4. **Role Validation** → Ensure user is usher/organizer/admin

### 2. Event Selection
1. **Dashboard** → View assigned events
2. **Event Selection** → Choose event for scanning
3. **Permission Check** → Verify usher assignment

### 3. QR Code Scanning
1. **Camera Permission** → Request camera access
2. **Scanner Screen** → Point camera at QR code
3. **Auto Scan** → Detect and process QR code
4. **Auto Check-in** → Immediate check-in without confirmation
5. **Feedback** → Visual/audio confirmation
6. **Continue** → Ready for next scan

### 4. Offline Handling
1. **Network Detection** → Monitor connectivity
2. **Offline Queue** → Store check-ins locally
3. **Auto Sync** → Sync when connection restored
4. **Conflict Resolution** → Handle sync conflicts

## State Management

The app uses **Provider** for state management with three main providers:

### AuthProvider
- User authentication state
- JWT token management
- Auto-login functionality

### EventProvider
- Event loading and caching
- Attendee management
- Event selection

### CheckInProvider
- Check-in operations
- Offline queue management
- Statistics tracking

## Offline Capability

### Local Storage
- **SQLite Database**: Complex data and offline queue
- **Shared Preferences**: Simple settings and tokens
- **Automatic Caching**: Events and attendees cached locally

### Sync Strategy
1. **Online Check-in** → Direct API call
2. **Offline Check-in** → Add to local queue
3. **Background Sync** → Auto-sync when connected
4. **Conflict Resolution** → Handle duplicate check-ins

## Performance Optimizations

### Camera Performance
- **Efficient Scanning**: 200ms scan delay to prevent duplicates
- **Auto-focus**: Continuous autofocus for better accuracy
- **Torch Support**: Built-in flashlight toggle

### Memory Management
- **Lazy Loading**: Load data only when needed
- **Image Caching**: Efficient image loading and caching
- **Background Tasks**: Minimize background processing

### Battery Optimization
- **Scan Cooldown**: Prevent excessive scanning
- **Background Modes**: Pause camera when app backgrounded
- **Efficient Networking**: Batch API calls when possible

## Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter test integration_test/
```

### Widget Tests
```bash
flutter test test/widget_test.dart
```

## Deployment

### Android Deployment

1. **Generate Release APK**:
   ```bash
   flutter build apk --release
   ```

2. **Upload to Play Store**:
   - Build AAB: `flutter build appbundle --release`
   - Upload via Play Console

### iOS Deployment

1. **Generate Release Build**:
   ```bash
   flutter build ios --release
   ```

2. **Archive in Xcode**:
   - Open `ios/Runner.xcworkspace`
   - Archive and upload to App Store Connect

## Configuration Options

### Environment Variables
Create `.env` files for different environments:

```env
# .env.development
API_BASE_URL=http://localhost:8000/api
DEBUG_MODE=true

# .env.production
API_BASE_URL=https://api.yourdomain.com/api
DEBUG_MODE=false
```

### App Settings
Users can configure:
- Sound feedback on/off
- Vibration feedback on/off
- Auto-sync enabled/disabled
- Camera torch default state

## Troubleshooting

### Common Issues

1. **Camera Not Working**:
   - Check camera permissions in device settings
   - Restart the app
   - Ensure good lighting conditions

2. **QR Codes Not Scanning**:
   - Clean camera lens
   - Ensure QR code is well-lit
   - Hold device steady
   - Check QR code format (should contain attendee ID)

3. **Login Issues**:
   - Verify internet connection
   - Check API endpoint configuration
   - Ensure user has usher/organizer/admin role

4. **Offline Sync Issues**:
   - Check network connectivity
   - Verify API endpoint accessibility
   - Clear app cache if needed

### Debug Mode
Enable debug logging by setting:
```dart
const bool debugMode = true; // in main.dart
```

## Support

For technical support or feature requests:
- **Email**: support@yourdomain.com
- **Documentation**: See `/docs` folder
- **Issue Tracker**: GitHub Issues

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Version History

### v1.0.0 (Current)
- ✅ Initial release
- ✅ QR code scanning with auto check-in
- ✅ Offline support with sync
- ✅ JWT authentication
- ✅ Event management
- ✅ Statistics dashboard

### Planned Features (v1.1.0)
- 🔄 Biometric authentication
- 🔄 Push notifications
- 🔄 Multi-language support
- 🔄 Advanced analytics
- 🔄 Batch operations
- 🔄 Export capabilities

---

**Built with ❤️ using Flutter for the VEMS ecosystem**
