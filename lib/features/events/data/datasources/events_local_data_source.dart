import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/error/exceptions.dart';
import '../models/event_model.dart';
import '../models/attendee_model.dart';

abstract class EventsLocalDataSource {
  Future<void> cacheUsherEvents(List<EventModel> events);
  Future<List<EventModel>?> getCachedUsherEvents();
  Future<void> cacheEventAttendees(int eventId, List<AttendeeModel> attendees);
  Future<List<AttendeeModel>?> getCachedEventAttendees(int eventId);
  Future<void> clearEventsCache();
}

class EventsLocalDataSourceImpl implements EventsLocalDataSource {
  final SharedPreferences sharedPreferences;

  EventsLocalDataSourceImpl(this.sharedPreferences);

  static const String _usherEventsKey = 'cached_usher_events';
  static const String _eventAttendeesKeyPrefix = 'cached_event_attendees_';

  @override
  Future<void> cacheUsherEvents(List<EventModel> events) async {
    try {
      final eventsJson = events.map((event) => event.toJson()).toList();
      await sharedPreferences.setString(
        _usherEventsKey,
        jsonEncode(eventsJson),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache usher events: $e');
    }
  }

  @override
  Future<List<EventModel>?> getCachedUsherEvents() async {
    try {
      final eventsString = sharedPreferences.getString(_usherEventsKey);
      if (eventsString != null) {
        final List<dynamic> eventsJson = jsonDecode(eventsString) as List<dynamic>;
        return eventsJson
            .map((json) => EventModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached usher events: $e');
    }
  }

  @override
  Future<void> cacheEventAttendees(int eventId, List<AttendeeModel> attendees) async {
    try {
      final attendeesJson = attendees.map((attendee) => attendee.toJson()).toList();
      await sharedPreferences.setString(
        '$_eventAttendeesKeyPrefix$eventId',
        jsonEncode(attendeesJson),
      );
    } catch (e) {
      throw CacheException(message: 'Failed to cache event attendees: $e');
    }
  }

  @override
  Future<List<AttendeeModel>?> getCachedEventAttendees(int eventId) async {
    try {
      final attendeesString = sharedPreferences.getString(
        '$_eventAttendeesKeyPrefix$eventId',
      );
      if (attendeesString != null) {
        final List<dynamic> attendeesJson = jsonDecode(attendeesString) as List<dynamic>;
        return attendeesJson
            .map((json) => AttendeeModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return null;
    } catch (e) {
      throw CacheException(message: 'Failed to get cached event attendees: $e');
    }
  }

  @override
  Future<void> clearEventsCache() async {
    try {
      // Clear usher events
      await sharedPreferences.remove(_usherEventsKey);
      
      // Clear all event attendees (this is a simplified approach)
      // In a production app, you might want to keep track of cached event IDs
      final keys = sharedPreferences.getKeys();
      for (final key in keys) {
        if (key.startsWith(_eventAttendeesKeyPrefix)) {
          await sharedPreferences.remove(key);
        }
      }
    } catch (e) {
      throw CacheException(message: 'Failed to clear events cache: $e');
    }
  }
}
