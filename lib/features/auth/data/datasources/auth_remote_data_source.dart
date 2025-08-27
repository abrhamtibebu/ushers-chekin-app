import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<Map<String, dynamic>> login(String email, String password);
  Future<void> logout(String token);
  Future<UserModel> getCurrentUser(String token);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl(this.dio);

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await dio.post(
        ApiConstants.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw ServerException(message: 'Login failed');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<void> logout(String token) async {
    try {
      await dio.post(
        ApiConstants.logout,
        options: Options(
          headers: {
            ApiConstants.authorization: '${ApiConstants.bearer} $token',
          },
        ),
      );
    } on DioException catch (e) {
      // Ignore logout errors - we'll clear local data anyway
      if (e.response?.statusCode != 401) {
        throw _handleDioException(e);
      }
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<UserModel> getCurrentUser(String token) async {
    try {
      final response = await dio.get(
        ApiConstants.me,
        options: Options(
          headers: {
            ApiConstants.authorization: '${ApiConstants.bearer} $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw ServerException(message: 'Failed to get current user');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  AppException _handleDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return NetworkException(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        return NetworkException(message: 'No internet connection');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;

        if (statusCode == 401) {
          return UnauthorizedException(message: 'Authentication failed');
        } else if (statusCode == 403) {
          return UnauthorizedException(message: 'Access denied');
        } else if (statusCode == 404) {
          return NotFoundException(message: data?['error'] ?? 'Resource not found');
        } else if (statusCode == 422) {
          return ValidationException(message: data?['error'] ?? 'Validation failed');
        } else {
          return ServerException(message: data?['error'] ?? 'Server error');
        }
      default:
        return UnknownException(message: 'An unexpected error occurred');
    }
  }
}
