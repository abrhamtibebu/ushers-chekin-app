import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../datasources/auth_local_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    if (await networkInfo.isConnected) {
      try {
        final response = await remoteDataSource.login(email, password);
        
        final token = response['access_token'] as String?;
        final userData = response['user'] as Map<String, dynamic>?;
        
        if (token == null || userData == null) {
          return const Left(ServerFailure(message: 'Invalid response format'));
        }

        final userModel = UserModel.fromJson(userData);
        
        // Check if user can check-in (has appropriate role)
        if (!userModel.canCheckIn) {
          return const Left(UnauthorizedFailure(
            message: 'Only ushers, organizers, and admins can use this app',
          ));
        }

        // Cache token and user data
        await localDataSource.cacheToken(token);
        await localDataSource.cacheUser(userModel);

        return Right(userModel.toEntity());
      } on AppException catch (e) {
        return Left(_mapExceptionToFailure(e));
      }
    } else {
      return const Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    try {
      final token = await localDataSource.getToken();
      
      if (token != null && await networkInfo.isConnected) {
        try {
          await remoteDataSource.logout(token);
        } catch (e) {
          // Continue with logout even if server request fails
        }
      }
      
      // Clear local data
      await localDataSource.clearAll();
      
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final token = await localDataSource.getToken();
      
      if (token == null) {
        return const Left(UnauthorizedFailure(message: 'No authentication token'));
      }

      if (await networkInfo.isConnected) {
        try {
          final userModel = await remoteDataSource.getCurrentUser(token);
          await localDataSource.cacheUser(userModel);
          return Right(userModel.toEntity());
        } on AppException catch (e) {
          // If remote fails, try to get cached user
          if (e is UnauthorizedException) {
            await localDataSource.clearAll();
            return Left(_mapExceptionToFailure(e));
          }
          
          final cachedUser = await localDataSource.getCachedUser();
          if (cachedUser != null) {
            return Right(cachedUser.toEntity());
          }
          
          return Left(_mapExceptionToFailure(e));
        }
      } else {
        // Offline - get cached user
        final cachedUser = await localDataSource.getCachedUser();
        if (cachedUser != null) {
          return Right(cachedUser.toEntity());
        }
        return const Left(CacheFailure(message: 'No cached user data'));
      }
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, bool>> checkAuthStatus() async {
    try {
      final token = await localDataSource.getToken();
      final cachedUser = await localDataSource.getCachedUser();
      
      if (token != null && cachedUser != null) {
        // Verify token is still valid if connected
        if (await networkInfo.isConnected) {
          try {
            await remoteDataSource.getCurrentUser(token);
            return const Right(true);
          } on AppException catch (e) {
            if (e is UnauthorizedException) {
              await localDataSource.clearAll();
              return const Right(false);
            }
            // If server error, assume token is still valid
            return const Right(true);
          }
        } else {
          // Offline - assume token is valid if we have cached data
          return const Right(true);
        }
      } else {
        return const Right(false);
      }
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> clearAuthData() async {
    try {
      await localDataSource.clearAll();
      return const Right(unit);
    } on AppException catch (e) {
      return Left(_mapExceptionToFailure(e));
    }
  }

  Failure _mapExceptionToFailure(AppException exception) {
    switch (exception.runtimeType) {
      case ServerException:
        return ServerFailure(message: exception.message);
      case NetworkException:
        return NetworkFailure(message: exception.message);
      case CacheException:
        return CacheFailure(message: exception.message);
      case ValidationException:
        return ValidationFailure(message: exception.message);
      case UnauthorizedException:
        return UnauthorizedFailure(message: exception.message);
      case NotFoundException:
        return NotFoundFailure(message: exception.message);
      case ConflictException:
        return ConflictFailure(message: exception.message);
      default:
        return UnknownFailure(message: exception.message);
    }
  }
}
