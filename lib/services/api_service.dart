import 'package:dio/dio.dart';
import 'package:usher_checkin_app/models/user.dart';
import 'package:usher_checkin_app/models/event.dart';
import 'package:usher_checkin_app/models/attendee.dart';
import 'package:usher_checkin_app/services/storage_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ApiService {
  static late Dio _dio;
  static const String baseUrl = 'http://localhost:8000/api'; // Update with actual URL
  
  static Future<void> init() async {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors
    _dio.interceptors.add(AuthInterceptor());
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
  }

  // Authentication endpoints
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  static Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (e) {
      // Ignore logout errors
    }
  }

  static Future<User> getCurrentUser() async {
    try {
      final response = await _dio.get('/auth/me');
      return User.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Event endpoints
  static Future<List<Event>> getUsherEvents() async {
    try {
      final response = await _dio.get('/usher/events');
      final List<dynamic> eventList = response.data;
      return eventList.map((json) => Event.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  static Future<List<Attendee>> getEventAttendees(int eventId) async {
    try {
      final response = await _dio.get('/events/$eventId/attendees');
      final List<dynamic> attendeeList = response.data;
      return attendeeList.map((json) => Attendee.fromJson(json)).toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Check-in endpoints
  static Future<Map<String, dynamic>> checkInAttendee(
    int eventId, 
    int attendeeId, 
    {String? location}
  ) async {
    try {
      final response = await _dio.post(
        '/events/$eventId/attendees/$attendeeId/check-in',
        data: {
          'checked_in': true,
          'check_in_time': DateTime.now().toIso8601String(),
          'location': location ?? 'gate_1',
        },
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  static Future<Map<String, dynamic>> checkInByQR(
    int eventId, 
    String qrData, 
    {String? location}
  ) async {
    try {
      // Extract attendee ID from QR data
      final attendeeId = int.tryParse(qrData);
      if (attendeeId == null) {
        throw Exception('Invalid QR code format');
      }

      return await checkInAttendee(eventId, attendeeId, location: location);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Batch check-in for offline sync
  static Future<Map<String, dynamic>> batchCheckIn(
    List<Map<String, dynamic>> checkIns
  ) async {
    try {
      final response = await _dio.post('/check-ins/batch', data: {
        'check_ins': checkIns,
      });
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Network connectivity check
  static Future<bool> isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Error handling
  static String _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.sendTimeout:
          return 'Connection timeout. Please check your internet connection.';
        case DioExceptionType.connectionError:
          return 'Unable to connect to server. Please check your internet connection.';
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final data = error.response?.data;
          
          if (statusCode == 401) {
            return 'Authentication failed. Please login again.';
          } else if (statusCode == 403) {
            return 'Access denied. You don\'t have permission for this action.';
          } else if (statusCode == 404) {
            return data?['error'] ?? 'Resource not found.';
          } else if (statusCode == 409) {
            return data?['error'] ?? 'Conflict occurred.';
          } else if (statusCode == 422) {
            return data?['error'] ?? 'Invalid data provided.';
          } else {
            return data?['error'] ?? 'Server error occurred.';
          }
        default:
          return 'An unexpected error occurred.';
      }
    }
    return error.toString();
  }
}

// Auth interceptor to add JWT token to requests
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await StorageService.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      // Token expired, clear it
      await StorageService.clearToken();
    }
    handler.next(err);
  }
}
