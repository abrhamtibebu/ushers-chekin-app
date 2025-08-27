class ApiConstants {
  // Base URL - Update this with your backend URL
  static const String baseUrl = 'http://localhost:8000/api';
  
  // Auth endpoints (matching Laravel routes exactly)
  static const String login = '/login';
  static const String logout = '/logout';  
  static const String me = '/me';
  
  // Events endpoints
  static const String usherEvents = '/usher/events';
  static const String eventAttendees = '/events/{eventId}/attendees';
  
  // Check-in endpoints
  static const String checkInAttendee = '/events/{eventId}/attendees/{attendeeId}/check-in';
  static const String checkInByQR = '/events/{eventId}/check-in-by-qr';
  static const String batchCheckIn = '/check-ins/batch';
  
  // Headers
  static const String contentType = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
}
