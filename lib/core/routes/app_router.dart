import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../di/injection_container.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/events/presentation/pages/dashboard_page.dart';
import '../../features/scanner/presentation/pages/scanner_page.dart';
import '../../features/events/presentation/bloc/events_bloc.dart';
import '../../features/checkin/presentation/bloc/checkin_bloc.dart';
import '../../features/scanner/presentation/bloc/scanner_bloc.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String scanner = '/scanner';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashPage(),
        );
        
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
        );
        
      case dashboard:
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<EventsBloc>(
                create: (context) => getIt<EventsBloc>()
                  ..add(const EventsEvent.loadUsherEvents()),
              ),
              BlocProvider<CheckInBloc>(
                create: (context) => getIt<CheckInBloc>(),
              ),
            ],
            child: const DashboardPage(),
          ),
        );
        
      case scanner:
        final args = settings.arguments as Map<String, dynamic>?;
        final eventId = args?['eventId'] as int?;
        
        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider<ScannerBloc>(
                create: (context) => getIt<ScannerBloc>(),
              ),
              BlocProvider<CheckInBloc>(
                create: (context) => getIt<CheckInBloc>(),
              ),
            ],
            child: ScannerPage(eventId: eventId),
          ),
        );
        
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
