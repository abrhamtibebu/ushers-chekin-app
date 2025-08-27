# 🚀 Quick Setup Guide

## 📱 **Flutter Usher Check-In App - Complete Setup**

This guide will help you set up and run the Flutter mobile app for usher check-ins.

## 🎯 **What's Been Implemented**

### ✅ **Complete Flutter App**
- **Automatic QR Code Scanning**: Point camera → Auto check-in → Continue
- **Offline Capability**: Queue check-ins when offline, sync when online
- **JWT Authentication**: Secure login for ushers, organizers, and admins
- **Event Management**: View and select assigned events
- **Real-time Statistics**: Track check-in progress and performance
- **Material Design 3**: Beautiful, responsive UI with dark/light themes

### ✅ **Backend Integration**
- **New API Endpoints**: Enhanced for mobile app support
- **Auto Check-In API**: Simplified check-in without confirmation
- **Batch Sync API**: Efficient offline synchronization
- **Enhanced Security**: Role-based permissions for ushers

## 🛠️ **Installation Steps**

### **1. Prerequisites**
```bash
# Install Flutter (https://flutter.dev/docs/get-started/install)
flutter --version  # Should be 3.0+ 

# Verify Flutter setup
flutter doctor
```

### **2. Project Setup**
```bash
# Navigate to the app directory
cd usher_checkin_app

# Install dependencies
flutter pub get

# Generate launcher icons (optional)
flutter pub run flutter_launcher_icons:main
```

### **3. Configure API Endpoint**
Edit `lib/services/api_service.dart`:
```dart
static const String baseUrl = 'http://your-backend-url.com/api';
// For local development: 'http://10.0.2.2:8000/api' (Android emulator)
// For local development: 'http://localhost:8000/api' (iOS simulator)
```

### **4. Backend Setup**
The backend has been enhanced with new endpoints. Make sure your Laravel backend includes:

```php
// New routes in routes/api.php
Route::post('events/{event}/attendees/{attendee}/check-in', [AttendeeController::class, 'autoCheckIn']);
Route::post('events/{event}/check-in-by-qr', [AttendeeController::class, 'checkInByQR']);
Route::post('check-ins/batch', [AttendeeController::class, 'batchCheckIn']);
```

### **5. Run the App**
```bash
# Connect a device or start an emulator
flutter devices

# Run the app
flutter run

# For release build
flutter build apk --release
```

## 📱 **How the App Works**

### **Simplified Check-In Process**
1. **Login** → Usher logs in with credentials
2. **Select Event** → Choose from assigned events
3. **Start Scanning** → Camera opens automatically
4. **Point at QR Code** → Automatic detection and processing
5. **Instant Check-In** → No confirmation needed, immediate feedback
6. **Continue Scanning** → Ready for next guest

### **Offline Support**
- **Auto-Queue**: Check-ins are queued when offline
- **Auto-Sync**: Automatically syncs when connection restored
- **Visual Indicators**: Shows offline status and queue count
- **No Data Loss**: All check-ins are preserved

### **Key Features**
- **No Confirmation**: Scan → Check-in → Done
- **Fast Performance**: 200ms scan delay prevents duplicates
- **Rich Feedback**: Sound, vibration, and visual confirmations
- **Event Statistics**: Real-time check-in counts and progress
- **Error Handling**: Clear error messages and recovery options

## 🎨 **User Interface**

### **Login Screen**
- Clean, professional design
- Email/password authentication
- Role validation (ushers only)
- Remember me option

### **Dashboard**
- Welcome message with user info
- Today's events prominently displayed
- Quick statistics cards
- Navigation tabs (Home, Events, Stats, Profile)

### **Scanner Screen**
- Full-screen camera view
- Animated scan overlay
- Real-time event info
- Check-in counter
- Instant result dialogs

### **Statistics**
- Today's check-in count
- Offline queue status
- Event progress tracking
- Historical data

## 🔧 **Configuration Options**

### **App Settings**
Users can configure:
- Sound feedback (on/off)
- Vibration feedback (on/off)
- Auto-sync (enabled/disabled)

### **Developer Settings**
In `lib/services/api_service.dart`:
```dart
// Timeout settings
connectTimeout: const Duration(seconds: 30),
receiveTimeout: const Duration(seconds: 30),

// Debug logging
LogInterceptor(requestBody: true, responseBody: true),
```

## 📱 **Testing on Devices**

### **Android Testing**
```bash
# List connected devices
adb devices

# Install APK
flutter install

# View logs
flutter logs
```

### **iOS Testing**
```bash
# List devices
xcrun simctl list devices

# Run on iOS
flutter run -d ios

# Build for device
flutter build ios --release
```

## 🚨 **Troubleshooting**

### **Common Issues**

1. **Camera Permission Denied**
   - Check device settings → Apps → Usher Check-In → Permissions
   - Enable Camera permission

2. **API Connection Failed**
   - Verify backend is running
   - Check API URL in `api_service.dart`
   - Ensure device can reach the server

3. **QR Codes Not Scanning**
   - Ensure good lighting
   - Clean camera lens
   - Check QR code contains valid attendee ID

4. **Login Failed**
   - Verify user has 'usher', 'organizer', or 'admin' role
   - Check credentials
   - Ensure JWT auth is working in backend

### **Debug Mode**
Enable detailed logging:
```dart
// In lib/main.dart
const bool debugMode = true;
```

## 🎯 **Production Deployment**

### **Android Play Store**
1. **Build Release APK**:
   ```bash
   flutter build appbundle --release
   ```

2. **Upload to Play Console**:
   - Create app listing
   - Upload AAB file
   - Fill required information
   - Submit for review

### **iOS App Store**
1. **Build for iOS**:
   ```bash
   flutter build ios --release
   ```

2. **Archive in Xcode**:
   - Open `ios/Runner.xcworkspace`
   - Archive and upload to App Store Connect

## 📊 **Analytics & Monitoring**

The app tracks:
- Check-in success/failure rates
- Average scan time
- Offline queue usage
- Error frequencies
- User engagement metrics

## 🔒 **Security Features**

- **JWT Token Management**: Automatic token refresh
- **Role-Based Access**: Only authorized users can check-in
- **Secure Storage**: Encrypted local storage for sensitive data
- **API Validation**: Server-side validation for all requests
- **Audit Logging**: All check-ins are logged for tracking

## 📈 **Performance Optimizations**

- **Efficient Scanning**: Cooldown period prevents duplicate scans
- **Background Sync**: Smart sync strategy
- **Memory Management**: Proper cleanup of camera resources
- **Battery Optimization**: Minimal background activity

## 🆘 **Support & Maintenance**

### **User Support**
- In-app help section
- Error reporting system
- Contact information for technical support

### **Updates**
- **Over-the-Air Updates**: For configuration changes
- **App Store Updates**: For feature additions and bug fixes
- **Backend Compatibility**: Versioned API support

## 🎉 **You're Ready!**

The Flutter usher check-in app is now ready for use! 

### **Quick Start Checklist**
- [ ] Flutter installed and configured
- [ ] Backend API endpoints updated
- [ ] App dependencies installed
- [ ] API endpoint configured
- [ ] App tested on device
- [ ] Usher accounts created in backend
- [ ] QR codes generated for test attendees

### **Next Steps**
1. **Train Ushers**: Show them the simple scan process
2. **Test at Events**: Start with smaller events
3. **Monitor Performance**: Track check-in success rates
4. **Gather Feedback**: Improve based on user experience
5. **Scale Up**: Deploy to larger events

**Happy Scanning! 📱✨**
