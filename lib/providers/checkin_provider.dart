import 'package:flutter/foundation.dart';
import 'package:usher_checkin_app/models/attendee.dart';
import 'package:usher_checkin_app/services/api_service.dart';
import 'package:usher_checkin_app/services/storage_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class CheckInResult {
  final bool success;
  final String message;
  final Attendee? attendee;
  final String? error;
  final bool isOffline;

  const CheckInResult({
    required this.success,
    required this.message,
    this.attendee,
    this.error,
    this.isOffline = false,
  });
}

class CheckInProvider with ChangeNotifier {
  List<Attendee> _todayCheckIns = [];
  Attendee? _lastCheckIn;
  bool _isProcessing = false;
  int _offlineQueueCount = 0;
  String? _errorMessage;

  List<Attendee> get todayCheckIns => _todayCheckIns;
  Attendee? get lastCheckIn => _lastCheckIn;
  int get todayCheckInCount => _todayCheckIns.length;
  bool get isProcessing => _isProcessing;
  int get offlineQueueCount => _offlineQueueCount;
  String? get errorMessage => _errorMessage;

  Future<void> init() async {
    await _loadTodayCheckIns();
    await _updateOfflineQueueCount();
  }

  Future<CheckInResult> performCheckIn(int eventId, String qrData) async {
    _setProcessing(true);
    clearError();

    try {
      // Check if we're online
      final isConnected = await ApiService.isConnected();
      
      if (isConnected) {
        return await _performOnlineCheckIn(eventId, qrData);
      } else {
        return await _performOfflineCheckIn(eventId, qrData);
      }
    } catch (e) {
      _setError('Check-in failed: ${e.toString()}');
      return CheckInResult(
        success: false,
        message: 'Check-in failed',
        error: e.toString(),
      );
    } finally {
      _setProcessing(false);
    }
  }

  Future<CheckInResult> _performOnlineCheckIn(int eventId, String qrData) async {
    try {
      final response = await ApiService.checkInByQR(eventId, qrData);
      
      if (response['success'] == true) {
        final attendeeData = response['attendee'] as Map<String, dynamic>;
        final attendee = Attendee.fromJson(attendeeData);
        
        // Update local state
        _addCheckIn(attendee);
        
        return CheckInResult(
          success: true,
          message: 'Check-in successful',
          attendee: attendee,
        );
      } else {
        final error = response['error'] as String? ?? 'Check-in failed';
        return CheckInResult(
          success: false,
          message: error,
          error: error,
        );
      }
    } catch (e) {
      // If API call fails, queue for offline sync
      return await _performOfflineCheckIn(eventId, qrData);
    }
  }

  Future<CheckInResult> _performOfflineCheckIn(int eventId, String qrData) async {
    try {
      // Extract attendee ID from QR data
      final attendeeId = int.tryParse(qrData);
      if (attendeeId == null) {
        return const CheckInResult(
          success: false,
          message: 'Invalid QR code format',
          error: 'Invalid QR code format',
        );
      }

      // Check if attendee exists in cache
      final cachedAttendees = await StorageService.getCachedAttendees(eventId);
      final attendeeData = cachedAttendees.firstWhere(
        (a) => a['id'] == attendeeId,
        orElse: () => {},
      );

      if (attendeeData.isEmpty) {
        return const CheckInResult(
          success: false,
          message: 'Attendee not found in cache',
          error: 'Attendee not found. Please sync when online.',
        );
      }

      // Check if already checked in
      if (attendeeData['checked_in'] == true) {
        final attendee = Attendee.fromJson(attendeeData);
        return CheckInResult(
          success: false,
          message: 'Already checked in',
          error: 'Guest already checked in at ${attendee.formattedCheckInTime}',
          attendee: attendee,
        );
      }

      // Add to offline queue
      await StorageService.addOfflineCheckIn({
        'event_id': eventId,
        'attendee_id': attendeeId,
        'qr_data': qrData,
        'check_in_time': DateTime.now().toIso8601String(),
        'location': 'gate_1',
      });

      // Update cache
      await StorageService.updateCachedAttendeeCheckIn(
        attendeeId,
        true,
        DateTime.now().toIso8601String(),
      );

      // Create temporary attendee for display
      final tempAttendee = Attendee.fromJson({
        ...attendeeData,
        'checked_in': true,
        'check_in_time': DateTime.now().toIso8601String(),
      });

      _addCheckIn(tempAttendee);
      await _updateOfflineQueueCount();

      return CheckInResult(
        success: true,
        message: 'Queued for sync when online',
        attendee: tempAttendee,
        isOffline: true,
      );
    } catch (e) {
      return CheckInResult(
        success: false,
        message: 'Offline check-in failed',
        error: e.toString(),
      );
    }
  }

  Future<void> syncOfflineCheckIns() async {
    if (_offlineQueueCount == 0) return;

    final isConnected = await ApiService.isConnected();
    if (!isConnected) return;

    try {
      final offlineCheckIns = await StorageService.getOfflineCheckIns();
      
      for (final checkIn in offlineCheckIns) {
        try {
          final response = await ApiService.checkInAttendee(
            checkIn['event_id'] as int,
            checkIn['attendee_id'] as int,
            location: checkIn['location'] as String?,
          );

          if (response['success'] == true) {
            await StorageService.markCheckInAsSynced(checkIn['id'] as int);
          }
        } catch (e) {
          // Continue with next check-in if one fails
          continue;
        }
      }

      await _updateOfflineQueueCount();
    } catch (e) {
      _setError('Sync failed: ${e.toString()}');
    }
  }

  Future<void> _loadTodayCheckIns() async {
    // Load today's check-ins from cache or API
    final today = DateTime.now();
    _todayCheckIns = _todayCheckIns.where((checkIn) {
      if (checkIn.checkInTime == null) return false;
      final checkInDate = checkIn.checkInTime!;
      return checkInDate.year == today.year &&
             checkInDate.month == today.month &&
             checkInDate.day == today.day;
    }).toList();

    if (_todayCheckIns.isNotEmpty) {
      _lastCheckIn = _todayCheckIns.last;
    }

    notifyListeners();
  }

  void _addCheckIn(Attendee attendee) {
    _todayCheckIns.add(attendee);
    _lastCheckIn = attendee;
    notifyListeners();
  }

  Future<void> _updateOfflineQueueCount() async {
    _offlineQueueCount = await StorageService.getOfflineCheckInCount();
    notifyListeners();
  }

  void _setProcessing(bool processing) {
    _isProcessing = processing;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Get check-in statistics
  Map<String, int> getCheckInStats() {
    final now = DateTime.now();
    final todayCount = _todayCheckIns.length;
    
    final thisWeekCount = _todayCheckIns.where((checkIn) {
      if (checkIn.checkInTime == null) return false;
      final diff = now.difference(checkIn.checkInTime!).inDays;
      return diff <= 7;
    }).length;

    return {
      'today': todayCount,
      'thisWeek': thisWeekCount,
      'offline': _offlineQueueCount,
    };
  }

  // Search attendee by name or email
  Future<List<Attendee>> searchAttendees(int eventId, String query) async {
    try {
      final cachedAttendees = await StorageService.getCachedAttendees(eventId);
      final attendees = cachedAttendees.map((data) => Attendee.fromJson(data)).toList();
      
      if (query.isEmpty) return attendees;
      
      final lowercaseQuery = query.toLowerCase();
      return attendees.where((attendee) {
        final name = attendee.guest.name.toLowerCase();
        final email = attendee.guest.email?.toLowerCase() ?? '';
        final company = attendee.guest.company?.toLowerCase() ?? '';
        
        return name.contains(lowercaseQuery) ||
               email.contains(lowercaseQuery) ||
               company.contains(lowercaseQuery);
      }).toList();
    } catch (e) {
      _setError('Search failed: ${e.toString()}');
      return [];
    }
  }

  // Manual check-in (for cases where QR code is not available)
  Future<CheckInResult> manualCheckIn(int eventId, int attendeeId) async {
    return performCheckIn(eventId, attendeeId.toString());
  }
}
