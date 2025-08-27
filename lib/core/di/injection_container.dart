import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:usher_checkin_app/core/network/dio_client.dart';
import 'package:usher_checkin_app/core/network/network_info.dart';
import 'package:usher_checkin_app/core/storage/storage_service.dart';
import 'package:usher_checkin_app/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:usher_checkin_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:usher_checkin_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:usher_checkin_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:usher_checkin_app/features/auth/domain/usecases/check_auth_status_usecase.dart';
import 'package:usher_checkin_app/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:usher_checkin_app/features/auth/domain/usecases/login_usecase.dart';
import 'package:usher_checkin_app/features/auth/domain/usecases/logout_usecase.dart';
import 'package:usher_checkin_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:usher_checkin_app/features/events/data/datasources/events_local_data_source.dart';
import 'package:usher_checkin_app/features/events/data/datasources/events_remote_data_source.dart';
import 'package:usher_checkin_app/features/events/data/repositories/events_repository_impl.dart';
import 'package:usher_checkin_app/features/events/domain/repositories/events_repository.dart';
import 'package:usher_checkin_app/features/events/domain/usecases/get_usher_events_usecase.dart';
import 'package:usher_checkin_app/features/events/domain/usecases/get_event_attendees_usecase.dart';
import 'package:usher_checkin_app/features/events/presentation/bloc/events_bloc.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> configureDependencies() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  final connectivity = Connectivity();
  getIt.registerLazySingleton<Connectivity>(() => connectivity);

  // Core
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt()));
  getIt.registerLazySingleton<DioClient>(() => DioClient());
  getIt.registerLazySingleton<Dio>(() => getIt<DioClient>().dio);
  getIt.registerLazySingleton<StorageService>(() => StorageService(getIt()));

  // Auth Feature
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton<LoginUseCase>(() => LoginUseCase(getIt()));
  getIt.registerLazySingleton<LogoutUseCase>(() => LogoutUseCase(getIt()));
  getIt.registerLazySingleton<GetCurrentUserUseCase>(
      () => GetCurrentUserUseCase(getIt()));
  getIt.registerLazySingleton<CheckAuthStatusUseCase>(
      () => CheckAuthStatusUseCase(getIt()));
  getIt.registerFactory<AuthBloc>(() => AuthBloc(
        loginUseCase: getIt(),
        logoutUseCase: getIt(),
        getCurrentUserUseCase: getIt(),
        checkAuthStatusUseCase: getIt(),
      ));

  // Events Feature
  getIt.registerLazySingleton<EventsRemoteDataSource>(
    () => EventsRemoteDataSourceImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<EventsLocalDataSource>(
    () => EventsLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<EventsRepository>(
    () => EventsRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton<GetUsherEventsUseCase>(
    () => GetUsherEventsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetEventAttendeesUseCase>(
    () => GetEventAttendeesUseCase(getIt()),
  );
  getIt.registerFactory<EventsBloc>(() => EventsBloc(
        getUsherEventsUseCase: getIt(),
        getEventAttendeesUseCase: getIt(),
      ));

  // TODO: Add Check-in and Scanner features when implemented
}
