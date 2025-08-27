import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:usher_checkin_app/core/di/injection_container.dart';
import 'package:usher_checkin_app/core/theme/app_theme.dart';
import 'package:usher_checkin_app/core/utils/bloc_observer.dart';
import 'package:usher_checkin_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:usher_checkin_app/features/auth/presentation/pages/splash_page.dart';
import 'package:usher_checkin_app/core/routes/app_router.dart';

import 'features/auth/presentation/bloc/auth_event.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection
  await configureDependencies();
  
  // Set up BLoC observer for debugging
  Bloc.observer = AppBlocObserver();
  
  runApp(const UsherCheckInApp());
}

class UsherCheckInApp extends StatelessWidget {
  const UsherCheckInApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>()..add(const AuthEvent.checkAuthStatus()),
        ),
      ],
      child: MaterialApp(
        title: 'Usher Check-In',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRouter.generateRoute,
        home: const SplashPage(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
