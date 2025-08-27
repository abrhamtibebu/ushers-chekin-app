import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:convert';

class StorageService {
  static late SharedPreferences _prefs;
  static Database? _database;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _initDatabase();
  }

  // Shared Preferences for simple data
  static Future<void> setToken(String token) async {
    await _prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    return _prefs.getString('auth_token');
  }

  static Future<void> clearToken() async {
    await _prefs.remove('auth_token');
  }

  static Future<void> setUser(Map<String, dynamic> user) async {
    await _prefs.setString('current_user', jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final userString = _prefs.getString('current_user');
    if (userString != null) {
      return jsonDecode(userString);
    }
    return null;
  }

  static Future<void> clearUser() async {
    await _prefs.remove('current_user');
  }

  static Future<void> setSelectedEvent(int eventId) async {
    await _prefs.setInt('selected_event_id', eventId);
  }

  static Future<int?> getSelectedEvent() async {
    return _prefs.getInt('selected_event_id');
  }

  static Future<void> clearAll() async {
    await _prefs.clear();
    if (_database != null) {
      await _database!.delete('offline_checkins');
      await _database!.delete('cached_events');
      await _database!.delete('cached_attendees');
    }
  }

  // SQLite Database for complex data and offline storage
  static Future<void> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'usher_checkin.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  static Future<void> _createDatabase(Database db, int version) async {
    // Offline check-ins table
    await db.execute('''
      CREATE TABLE offline_checkins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        attendee_id INTEGER NOT NULL,
        qr_data TEXT NOT NULL,
        check_in_time TEXT NOT NULL,
        location TEXT,
        synced INTEGER DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // Cached events table
    await db.execute('''
      CREATE TABLE cached_events (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        start_date TEXT,
        end_date TEXT,
        location TEXT,
        status TEXT NOT NULL,
        image_url TEXT,
        organizer_id INTEGER NOT NULL,
        data TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');

    // Cached attendees table
    await db.execute('''
      CREATE TABLE cached_attendees (
        id INTEGER PRIMARY KEY,
        event_id INTEGER NOT NULL,
        guest_id INTEGER NOT NULL,
        checked_in INTEGER DEFAULT 0,
        check_in_time TEXT,
        data TEXT NOT NULL,
        cached_at TEXT NOT NULL
      )
    ''');
  }

  // Offline check-ins
  static Future<int> addOfflineCheckIn(Map<String, dynamic> checkIn) async {
    if (_database == null) return -1;
    
    return await _database!.insert('offline_checkins', {
      'event_id': checkIn['event_id'],
      'attendee_id': checkIn['attendee_id'],
      'qr_data': checkIn['qr_data'],
      'check_in_time': checkIn['check_in_time'],
      'location': checkIn['location'],
      'synced': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<List<Map<String, dynamic>>> getOfflineCheckIns() async {
    if (_database == null) return [];
    
    return await _database!.query(
      'offline_checkins',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'created_at ASC',
    );
  }

  static Future<void> markCheckInAsSynced(int id) async {
    if (_database == null) return;
    
    await _database!.update(
      'offline_checkins',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> getOfflineCheckInCount() async {
    if (_database == null) return 0;
    
    final result = await _database!.query(
      'offline_checkins',
      columns: ['COUNT(*) as count'],
      where: 'synced = ?',
      whereArgs: [0],
    );
    
    return result.first['count'] as int;
  }

  // Cached events
  static Future<void> cacheEvents(List<Map<String, dynamic>> events) async {
    if (_database == null) return;
    
    final batch = _database!.batch();
    
    // Clear existing cache
    batch.delete('cached_events');
    
    // Insert new events
    for (final event in events) {
      batch.insert('cached_events', {
        'id': event['id'],
        'name': event['name'],
        'description': event['description'],
        'start_date': event['start_date'],
        'end_date': event['end_date'],
        'location': event['location'],
        'status': event['status'],
        'image_url': event['image_url'],
        'organizer_id': event['organizer_id'],
        'data': jsonEncode(event),
        'cached_at': DateTime.now().toIso8601String(),
      });
    }
    
    await batch.commit();
  }

  static Future<List<Map<String, dynamic>>> getCachedEvents() async {
    if (_database == null) return [];
    
    final results = await _database!.query('cached_events');
    return results.map((row) => jsonDecode(row['data'] as String) as Map<String, dynamic>).toList();
  }

  // Cached attendees
  static Future<void> cacheAttendees(int eventId, List<Map<String, dynamic>> attendees) async {
    if (_database == null) return;
    
    final batch = _database!.batch();
    
    // Clear existing cache for this event
    batch.delete('cached_attendees', where: 'event_id = ?', whereArgs: [eventId]);
    
    // Insert new attendees
    for (final attendee in attendees) {
      batch.insert('cached_attendees', {
        'id': attendee['id'],
        'event_id': eventId,
        'guest_id': attendee['guest_id'],
        'checked_in': attendee['checked_in'] ? 1 : 0,
        'check_in_time': attendee['check_in_time'],
        'data': jsonEncode(attendee),
        'cached_at': DateTime.now().toIso8601String(),
      });
    }
    
    await batch.commit();
  }

  static Future<List<Map<String, dynamic>>> getCachedAttendees(int eventId) async {
    if (_database == null) return [];
    
    final results = await _database!.query(
      'cached_attendees',
      where: 'event_id = ?',
      whereArgs: [eventId],
    );
    
    return results.map((row) => jsonDecode(row['data'] as String) as Map<String, dynamic>).toList();
  }

  // Update attendee check-in status in cache
  static Future<void> updateCachedAttendeeCheckIn(int attendeeId, bool checkedIn, String? checkInTime) async {
    if (_database == null) return;
    
    await _database!.update(
      'cached_attendees',
      {
        'checked_in': checkedIn ? 1 : 0,
        'check_in_time': checkInTime,
      },
      where: 'id = ?',
      whereArgs: [attendeeId],
    );
  }

  // Settings
  static Future<void> setSoundEnabled(bool enabled) async {
    await _prefs.setBool('sound_enabled', enabled);
  }

  static Future<bool> getSoundEnabled() async {
    return _prefs.getBool('sound_enabled') ?? true;
  }

  static Future<void> setVibrationEnabled(bool enabled) async {
    await _prefs.setBool('vibration_enabled', enabled);
  }

  static Future<bool> getVibrationEnabled() async {
    return _prefs.getBool('vibration_enabled') ?? true;
  }

  static Future<void> setAutoSyncEnabled(bool enabled) async {
    await _prefs.setBool('auto_sync_enabled', enabled);
  }

  static Future<bool> getAutoSyncEnabled() async {
    return _prefs.getBool('auto_sync_enabled') ?? true;
  }
}
