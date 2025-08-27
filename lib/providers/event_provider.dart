import 'package:flutter/foundation.dart';
import 'package:usher_checkin_app/models/event.dart';
import 'package:usher_checkin_app/models/attendee.dart';
import 'package:usher_checkin_app/services/api_service.dart';
import 'package:usher_checkin_app/services/storage_service.dart';

enum EventLoadingState {
  initial,
  loading,
  loaded,
  error,
}

class EventProvider with ChangeNotifier {
  List<Event> _events = [];
  List<Attendee> _attendees = [];
  EventLoadingState _state = EventLoadingState.initial;
  String? _errorMessage;
  Event? _selectedEvent;

  List<Event> get events => _events;
  List<Attendee> get attendees => _attendees;
  EventLoadingState get state => _state;
  String? get errorMessage => _errorMessage;
  Event? get selectedEvent => _selectedEvent;
  bool get isLoading => _state == EventLoadingState.loading;
  bool get hasEvents => _events.isNotEmpty;

  Future<void> init() async {
    await loadEvents();
    await _loadSelectedEvent();
  }

  Future<void> loadEvents({bool forceRefresh = false}) async {
    if (_state == EventLoadingState.loading) return;
    
    _setState(EventLoadingState.loading);

    try {
      // Try to load from API first
      final isConnected = await ApiService.isConnected();
      
      if (isConnected || forceRefresh) {
        try {
          final apiEvents = await ApiService.getUsherEvents();
          _events = apiEvents;
          
          // Cache events for offline use
          final eventsJson = apiEvents.map((e) => e.toJson()).toList();
          await StorageService.cacheEvents(eventsJson);
          
          _setState(EventLoadingState.loaded);
        } catch (e) {
          // If API fails, try to load from cache
          await _loadEventsFromCache();
        }
      } else {
        // Load from cache when offline
        await _loadEventsFromCache();
      }

      // Load attendees for the selected event
      if (_selectedEvent != null) {
        await loadAttendees(_selectedEvent!.id);
      }
    } catch (e) {
      _setError('Failed to load events: ${e.toString()}');
    }
  }

  Future<void> _loadEventsFromCache() async {
    try {
      final cachedEvents = await StorageService.getCachedEvents();
      _events = cachedEvents.map((json) => Event.fromJson(json)).toList();
      
      if (_events.isNotEmpty) {
        _setState(EventLoadingState.loaded);
      } else {
        _setError('No cached events available. Please connect to internet.');
      }
    } catch (e) {
      _setError('Failed to load cached events: ${e.toString()}');
    }
  }

  Future<void> loadAttendees(int eventId, {bool forceRefresh = false}) async {
    try {
      final isConnected = await ApiService.isConnected();
      
      if (isConnected || forceRefresh) {
        try {
          final apiAttendees = await ApiService.getEventAttendees(eventId);
          _attendees = apiAttendees;
          
          // Cache attendees for offline use
          final attendeesJson = apiAttendees.map((a) => a.toJson()).toList();
          await StorageService.cacheAttendees(eventId, attendeesJson);
        } catch (e) {
          // If API fails, load from cache
          await _loadAttendeesFromCache(eventId);
        }
      } else {
        // Load from cache when offline
        await _loadAttendeesFromCache(eventId);
      }
      
      notifyListeners();
    } catch (e) {
      _setError('Failed to load attendees: ${e.toString()}');
    }
  }

  Future<void> _loadAttendeesFromCache(int eventId) async {
    try {
      final cachedAttendees = await StorageService.getCachedAttendees(eventId);
      _attendees = cachedAttendees.map((json) => Attendee.fromJson(json)).toList();
    } catch (e) {
      _setError('Failed to load cached attendees: ${e.toString()}');
    }
  }

  Future<void> selectEvent(Event event) async {
    _selectedEvent = event;
    await StorageService.setSelectedEvent(event.id);
    await loadAttendees(event.id);
    notifyListeners();
  }

  Future<void> _loadSelectedEvent() async {
    try {
      final selectedEventId = await StorageService.getSelectedEvent();
      if (selectedEventId != null && _events.isNotEmpty) {
        final event = _events.firstWhere(
          (e) => e.id == selectedEventId,
          orElse: () => _events.first,
        );
        _selectedEvent = event;
        await loadAttendees(event.id);
      }
    } catch (e) {
      // Ignore errors when loading selected event
    }
  }

  Future<void> refreshSelectedEvent() async {
    if (_selectedEvent != null) {
      await loadAttendees(_selectedEvent!.id, forceRefresh: true);
    }
  }

  void updateAttendeeCheckIn(int attendeeId, bool checkedIn, DateTime? checkInTime) {
    final index = _attendees.indexWhere((a) => a.id == attendeeId);
    if (index != -1) {
      final attendee = _attendees[index];
      _attendees[index] = Attendee(
        id: attendee.id,
        eventId: attendee.eventId,
        guestId: attendee.guestId,
        guestTypeId: attendee.guestTypeId,
        guest: attendee.guest,
        guestType: attendee.guestType,
        checkedIn: checkedIn,
        checkInTime: checkInTime,
        checkedInBy: attendee.checkedInBy,
        checkInLocation: attendee.checkInLocation,
        qrCode: attendee.qrCode,
      );
      notifyListeners();
    }
  }

  List<Event> get todayEvents {
    final today = DateTime.now();
    return _events.where((event) {
      if (event.startDate == null) return false;
      final eventDate = event.startDate!;
      return eventDate.year == today.year &&
             eventDate.month == today.month &&
             eventDate.day == today.day;
    }).toList();
  }

  List<Event> get upcomingEvents {
    final now = DateTime.now();
    return _events.where((event) {
      if (event.startDate == null) return false;
      return event.startDate!.isAfter(now);
    }).toList();
  }

  List<Attendee> get checkedInAttendees {
    return _attendees.where((attendee) => attendee.checkedIn).toList();
  }

  List<Attendee> get pendingAttendees {
    return _attendees.where((attendee) => !attendee.checkedIn).toList();
  }

  int get totalAttendees => _attendees.length;
  int get checkedInCount => checkedInAttendees.length;
  int get pendingCount => pendingAttendees.length;
  
  double get checkInProgress {
    if (totalAttendees == 0) return 0.0;
    return checkedInCount / totalAttendees;
  }

  Event? getEventById(int id) {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (e) {
      return null;
    }
  }

  Attendee? getAttendeeById(int id) {
    try {
      return _attendees.firstWhere((attendee) => attendee.id == id);
    } catch (e) {
      return null;
    }
  }

  List<Attendee> searchAttendees(String query) {
    if (query.isEmpty) return _attendees;
    
    final lowercaseQuery = query.toLowerCase();
    return _attendees.where((attendee) {
      final name = attendee.guest.name.toLowerCase();
      final email = attendee.guest.email?.toLowerCase() ?? '';
      final company = attendee.guest.company?.toLowerCase() ?? '';
      
      return name.contains(lowercaseQuery) ||
             email.contains(lowercaseQuery) ||
             company.contains(lowercaseQuery);
    }).toList();
  }

  Map<String, int> getEventStats() {
    return {
      'total_events': _events.length,
      'today_events': todayEvents.length,
      'upcoming_events': upcomingEvents.length,
      'total_attendees': totalAttendees,
      'checked_in': checkedInCount,
      'pending': pendingCount,
    };
  }

  void _setState(EventLoadingState newState) {
    _state = newState;
    if (newState != EventLoadingState.error) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  void _setError(String message) {
    _state = EventLoadingState.error;
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    if (_events.isNotEmpty) {
      _state = EventLoadingState.loaded;
    } else {
      _state = EventLoadingState.initial;
    }
    notifyListeners();
  }
}
