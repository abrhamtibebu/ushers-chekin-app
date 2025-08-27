import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../features/auth/data/datasources/auth_local_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/domain/usecases/check_auth_status_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/events/data/datasources/events_local_data_source.dart';
import '../../features/events/data/datasources/events_remote_data_source.dart';
import '../../features/events/data/repositories/events_repository_impl.dart';
import '../../features/events/domain/repositories/events_repository.dart';
import '../../features/events/domain/usecases/get_usher_events_usecase.dart';
import '../../features/events/domain/usecases/get_event_attendees_usecase.dart';
import '../../features/events/presentation/bloc/events_bloc.dart';

import '../../features/checkin/data/datasources/checkin_local_data_source.dart';
import '../../features/checkin/data/datasources/checkin_remote_data_source.dart';
import '../../features/checkin/data/repositories/checkin_repository_impl.dart';
import '../../features/checkin/domain/repositories/checkin_repository.dart';
import '../../features/checkin/domain/usecases/check_in_attendee_usecase.dart';
import '../../features/checkin/domain/usecases/sync_offline_checkins_usecase.dart';
import '../../features/checkin/presentation/bloc/checkin_bloc.dart';

import '../../features/scanner/presentation/bloc/scanner_bloc.dart';

import '../../core/network/network_info.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/storage_service.dart';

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
  getIt.registerLazySingleton<GetCurrentUserUseCase>(() => GetCurrentUserUseCase(getIt()));
  getIt.registerLazySingleton<CheckAuthStatusUseCase>(() => CheckAuthStatusUseCase(getIt()));
  getIt.registerFactory<AuthBloc>(() => AuthBloc(
    loginUseCase: getIt(),
    logoutUseCase: getIt(),
    getCurrentUserUseCase: getIt(),
    checkAuthStatusUseCase: getIt(),
  ));
  
  // Events Feature
  getIt.registerLazySingleton<EventsRemoteDataSource>(
    () => EventsRemoteDataSourceImpl(getIt()),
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
  getIt.registerLazySingleton<GetUsherEventsUseCase>(() => GetUsherEventsUseCase(getIt()));
  getIt.registerLazySingleton<GetEventAttendeesUseCase>(() => GetEventAttendeesUseCase(getIt()));
  getIt.registerFactory<EventsBloc>(() => EventsBloc(
    getUsherEventsUseCase: getIt(),
    getEventAttendeesUseCase: getIt(),
  ));
  
  // Check-in Feature
  getIt.registerLazySingleton<CheckInRemoteDataSource>(
    () => CheckInRemoteDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<CheckInLocalDataSource>(
    () => CheckInLocalDataSourceImpl(getIt()),
  );
  getIt.registerLazySingleton<CheckInRepository>(
    () => CheckInRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      networkInfo: getIt(),
    ),
  );
  getIt.registerLazySingleton<CheckInAttendeeUseCase>(() => CheckInAttendeeUseCase(getIt()));
  getIt.registerLazySingleton<SyncOfflineCheckInsUseCase>(() => SyncOfflineCheckInsUseCase(getIt()));
  getIt.registerFactory<CheckInBloc>(() => CheckInBloc(
    checkInAttendeeUseCase: getIt(),
    syncOfflineCheckInsUseCase: getIt(),
  ));
  
  // Scanner Feature
  getIt.registerFactory<ScannerBloc>(() => ScannerBloc());
}
