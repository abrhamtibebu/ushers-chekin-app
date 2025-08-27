import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usher_checkin_app/providers/auth_provider.dart';
import 'package:usher_checkin_app/providers/checkin_provider.dart';
import 'package:usher_checkin_app/providers/event_provider.dart';
import 'package:usher_checkin_app/screens/splash_screen.dart';
import 'package:usher_checkin_app/screens/login_screen.dart';
import 'package:usher_checkin_app/screens/dashboard_screen.dart';
import 'package:usher_checkin_app/screens/scanner_screen.dart';
import 'package:usher_checkin_app/services/api_service.dart';
import 'package:usher_checkin_app/services/storage_service.dart';
import 'package:usher_checkin_app/utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize services
  await StorageService.init();
  await ApiService.init();
  
  runApp(const UsherCheckInApp());
}

class UsherCheckInApp extends StatelessWidget {
  const UsherCheckInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => EventProvider()),
        ChangeNotifierProvider(create: (_) => CheckInProvider()),
      ],
      child: MaterialApp(
        title: 'Usher Check-In',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: '/',
        routes: {
          '/': (context) => const SplashScreen(),
          '/login': (context) => const LoginScreen(),
          '/dashboard': (context) => const DashboardScreen(),
          '/scanner': (context) => const ScannerScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
