# 🚀 Development Guide - Usher Check-In App

## 📋 **Quick Start Checklist**

### **1. Environment Setup**
```bash
# Ensure Flutter is installed and in PATH
flutter --version

# Navigate to project directory  
cd usher_checkin_app

# Install dependencies
flutter pub get

# Generate missing code
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### **2. Configuration**
- [ ] **Update Backend URL** in `lib/core/constants/api_constants.dart`
- [ ] **Configure Network Security** for Android (if needed)
- [ ] **Set up Android/iOS permissions** for camera and network

### **3. Run the App**
```bash
# Debug mode
flutter run

# Release mode  
flutter run --release
```

---

## 🏗️ **Architecture Overview**

### **Clean Architecture Layers**
```
📱 PRESENTATION LAYER (UI + BLoC)
    ↓ Events & States
🎯 DOMAIN LAYER (Business Logic)
    ↓ Use Cases
💾 DATA LAYER (API + Cache)
```

### **Feature Structure**
```
features/
├── auth/
│   ├── domain/entities/user.dart
│   ├── domain/usecases/login_usecase.dart
│   ├── data/models/user_model.dart
│   ├── data/datasources/auth_remote_data_source.dart
│   └── presentation/bloc/auth_bloc.dart
├── events/
│   ├── domain/entities/event.dart
│   ├── domain/usecases/get_usher_events_usecase.dart
│   ├── data/models/event_model.dart
│   └── presentation/bloc/events_bloc.dart
└── [checkin, scanner] # Ready to implement
```

---

## 🔧 **Implementation Status**

### **✅ Completed Features**

#### **Authentication System**
- [x] Login/Logout with JWT
- [x] Secure token storage
- [x] Auto token refresh
- [x] Role-based access (usher, organizer, admin)
- [x] Offline auth validation

#### **Events Management**  
- [x] Load usher's assigned events
- [x] Event caching for offline access
- [x] Real-time data sync
- [x] Dashboard with statistics
- [x] Event cards with status indicators

#### **Core Infrastructure**
- [x] Clean Architecture setup
- [x] BLoC state management
- [x] Dependency injection (GetIt)
- [x] Error handling framework
- [x] Network connectivity detection
- [x] Material Design 3 theming

### **🔄 Next Implementation Steps**

#### **1. Check-In Feature**
```dart
// Domain Layer
class CheckInUseCase {
  Future<Either<Failure, CheckInResult>> call(CheckInParams params);
}

// Presentation Layer  
class CheckInBloc extends Bloc<CheckInEvent, CheckInState> {
  // Handle online/offline check-ins
  // Batch sync when online
}
```

#### **2. QR Scanner Feature**
```dart
// Integration needed
dependencies:
  mobile_scanner: ^3.5.6  # QR scanning
  permission_handler: ^11.1.0  # Camera permissions
```

#### **3. Offline Sync**
```dart
// Queue offline check-ins
class OfflineCheckInQueue {
  Future<void> queueCheckIn(CheckInData data);
  Future<void> syncWhenOnline();
}
```

---

## 🎯 **Development Workflow**

### **Adding a New Feature**

#### **1. Domain Layer (Business Logic)**
```dart
// 1. Create entity
class NewFeature extends Equatable {
  final int id;
  final String name;
  // ... properties
}

// 2. Create repository interface
abstract class NewFeatureRepository {
  Future<Either<Failure, List<NewFeature>>> getItems();
}

// 3. Create use case
class GetNewFeatureUseCase implements UseCase<List<NewFeature>, NoParams> {
  final NewFeatureRepository repository;
  GetNewFeatureUseCase(this.repository);
  
  @override
  Future<Either<Failure, List<NewFeature>>> call(NoParams params) {
    return repository.getItems();
  }
}
```

#### **2. Data Layer (API + Cache)**
```dart
// 1. Create model with JSON serialization
@JsonSerializable()
class NewFeatureModel extends NewFeature {
  // fromJson, toJson, toEntity methods
}

// 2. Create remote data source
class NewFeatureRemoteDataSource {
  Future<List<NewFeatureModel>> getItems();
}

// 3. Create local data source  
class NewFeatureLocalDataSource {
  Future<void> cacheItems(List<NewFeatureModel> items);
  Future<List<NewFeatureModel>?> getCachedItems();
}

// 4. Implement repository
class NewFeatureRepositoryImpl implements NewFeatureRepository {
  // Combine remote + local data sources
  // Handle online/offline scenarios
}
```

#### **3. Presentation Layer (UI + BLoC)**
```dart
// 1. Create BLoC events
@freezed
class NewFeatureEvent with _$NewFeatureEvent {
  const factory NewFeatureEvent.load() = LoadNewFeature;
}

// 2. Create BLoC states
@freezed  
class NewFeatureState with _$NewFeatureState {
  const factory NewFeatureState.loading() = NewFeatureLoading;
  const factory NewFeatureState.loaded(List<NewFeature> items) = NewFeatureLoaded;
}

// 3. Create BLoC
class NewFeatureBloc extends Bloc<NewFeatureEvent, NewFeatureState> {
  // Handle events and emit states
}

// 4. Create UI
class NewFeaturePage extends StatelessWidget {
  Widget build(BuildContext context) {
    return BlocBuilder<NewFeatureBloc, NewFeatureState>(
      builder: (context, state) => state.when(
        loading: () => CircularProgressIndicator(),
        loaded: (items) => ListView(children: items.map(...)),
      ),
    );
  }
}
```

#### **4. Dependency Injection**
```dart
// Add to injection_container.dart
getIt.registerLazySingleton<NewFeatureRepository>(
  () => NewFeatureRepositoryImpl(/* dependencies */),
);
getIt.registerFactory<NewFeatureBloc>(
  () => NewFeatureBloc(useCase: getIt()),
);
```

---

## 🧪 **Testing Strategy**

### **Unit Tests**
```dart
// Test use cases
test('should return list when repository succeeds', () async {
  // Arrange
  when(mockRepository.getItems()).thenAnswer((_) async => Right([]));
  
  // Act  
  final result = await useCase(NoParams());
  
  // Assert
  expect(result, Right([]));
});

// Test BLoCs
blocTest<NewFeatureBloc, NewFeatureState>(
  'emits loaded state when data is fetched successfully',
  build: () => NewFeatureBloc(useCase: mockUseCase),
  act: (bloc) => bloc.add(NewFeatureEvent.load()),
  expect: () => [NewFeatureLoading(), NewFeatureLoaded([])],
);
```

### **Integration Tests**
```dart
// Test API integration
test('should return valid data from API', () async {
  final dataSource = NewFeatureRemoteDataSourceImpl(dio);
  final result = await dataSource.getItems();
  expect(result, isA<List<NewFeatureModel>>());
});
```

---

## 🔍 **Debugging Guide**

### **Common Issues**

#### **1. API Connection Failed**
```dart
// Check network connectivity
final isConnected = await networkInfo.isConnected;
print('Network connected: $isConnected');

// Verify API constants
print('Base URL: ${ApiConstants.baseUrl}');
print('Endpoint: ${ApiConstants.usherEvents}');
```

#### **2. BLoC State Not Updating**
```dart
// Add BLoC observer for debugging
class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    print('${bloc.runtimeType} $change');
    super.onChange(bloc, change);
  }
}
```

#### **3. JSON Serialization Errors**
```bash
# Regenerate JSON serialization
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### **Debug Tools**
- **Flutter Inspector**: Widget tree visualization
- **BLoC Observer**: State change monitoring  
- **Network Inspector**: API call debugging
- **Dart DevTools**: Performance profiling

---

## 📱 **Platform-Specific Setup**

### **Android Configuration**
```xml
<!-- android/app/src/main/AndroidManifest.xml -->
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### **iOS Configuration**
```xml
<!-- ios/Runner/Info.plist -->
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to scan QR codes</string>
<key>NSLocalNetworkUsageDescription</key>
<string>This app needs network access to sync data</string>
```

---

## 🚀 **Deployment**

### **Build for Release**
```bash
# Android APK
flutter build apk --release

# Android App Bundle (recommended)
flutter build appbundle --release

# iOS
flutter build ios --release
```

### **Backend Configuration**
- [ ] Update CORS settings for mobile app
- [ ] Configure rate limiting for mobile endpoints
- [ ] Set up proper SSL certificates
- [ ] Configure JWT token expiration
- [ ] Set up API monitoring and logging

---

## 📚 **Key Dependencies**

### **State Management**
- `flutter_bloc: ^8.1.3` - BLoC pattern implementation
- `bloc: ^8.1.2` - Core BLoC library

### **Networking**  
- `dio: ^5.4.0` - HTTP client
- `connectivity_plus: ^5.0.2` - Network monitoring

### **Storage**
- `shared_preferences: ^2.2.2` - Simple key-value storage
- `flutter_secure_storage: ^9.0.0` - Secure token storage

### **Code Generation**
- `freezed: ^2.4.6` - Immutable classes
- `json_annotation: ^4.9.0` - JSON serialization
- `build_runner: ^2.4.7` - Code generation

### **UI/UX**
- `mobile_scanner: ^3.5.6` - QR code scanning
- `vibration: ^1.8.4` - Haptic feedback

---

## 🎯 **Performance Tips**

### **1. Optimize Network Calls**
```dart
// Use caching headers
final options = Options(
  headers: {'Cache-Control': 'max-age=300'},
);
```

### **2. Lazy Loading**
```dart
// Load data only when needed
late final EventsBloc _eventsBloc = getIt<EventsBloc>();
```

### **3. Image Optimization**
```dart
// Use cached network images
CachedNetworkImage(
  imageUrl: event.imageUrl,
  placeholder: (context, url) => CircularProgressIndicator(),
);
```

### **4. Memory Management**
```dart
// Dispose controllers and streams
@override
void dispose() {
  _controller.dispose();
  _subscription.cancel();
  super.dispose();
}
```

---

## ✅ **Ready for Production**

The app architecture is **production-ready** with:

- 🔒 **Security**: JWT authentication, secure storage
- 📱 **Mobile-First**: Offline support, responsive design
- 🏗️ **Scalable**: Clean architecture, modular features
- 🧪 **Testable**: Unit and integration test ready
- 📊 **Maintainable**: Clear separation of concerns
- 🚀 **Performant**: Optimized networking and caching

**Start implementing the remaining features following this guide!** 🎉
