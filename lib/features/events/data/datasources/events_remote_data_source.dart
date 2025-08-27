import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/storage_service.dart';
import '../models/event_model.dart';
import '../models/attendee_model.dart';

abstract class EventsRemoteDataSource {
  Future<List<EventModel>> getUsherEvents();
  Future<List<AttendeeModel>> getEventAttendees(int eventId);
}

class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
  final Dio dio;
  final StorageService storageService;

  EventsRemoteDataSourceImpl(this.dio, this.storageService);

  @override
  Future<List<EventModel>> getUsherEvents() async {
    try {
      final token = storageService.getToken();
      if (token == null) {
        throw const UnauthorizedException(message: 'No authentication token');
      }

      final response = await dio.get(
        ApiConstants.usherEvents,
        options: Options(
          headers: {
            ApiConstants.authorization: '${ApiConstants.bearer} $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> eventsData = response.data as List<dynamic>;
        return eventsData
            .map((json) => EventModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch usher events');
      }
    } on DioException catch (e) {
      throw _handleDioException(e);
    } catch (e) {
      throw UnknownException(message: e.toString());
    }
  }

  @override
  Future<List<AttendeeModel>> getEventAttendees(int eventId) async {
    try {
      final token = storageService.getToken();
      if (token == null) {
        throw const UnauthorizedException(message: 'No authentication token');
      }

      final endpoint = ApiConstants.eventAttendees.replaceAll('{eventId}', eventId.toString());
      
      final response = await dio.get(
        endpoint,
        options: Options(
          headers: {
            ApiConstants.authorization: '${ApiConstants.bearer} $token',
          },
        ),
      );

      if (response.statusCode == 200) {
        final List<dynamic> attendeesData = response.data as List<dynamic>;
        return attendeesData
            .map((json) => AttendeeModel.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw ServerException(message: 'Failed to fetch event attendees');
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
        return const NetworkException(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;

        if (statusCode == 401) {
          return const UnauthorizedException(message: 'Authentication failed');
        } else if (statusCode == 403) {
          return const UnauthorizedException(message: 'Access denied');
        } else if (statusCode == 404) {
          return NotFoundException(message: data?['error'] ?? 'Resource not found');
        } else {
          return ServerException(message: data?['error'] ?? 'Server error');
        }
      default:
        return const UnknownException(message: 'An unexpected error occurred');
    }
  }
}
