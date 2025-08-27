class Guest {
  final int id;
  final String? uuid;
  final String name;
  final String? email;
  final String? phone;
  final String? company;
  final String? jobTitle;
  final String? profilePicture;

  const Guest({
    required this.id,
    this.uuid,
    required this.name,
    this.email,
    this.phone,
    this.company,
    this.jobTitle,
    this.profilePicture,
  });

  factory Guest.fromJson(Map<String, dynamic> json) {
    return Guest(
      id: json['id'] as int,
      uuid: json['uuid'] as String?,
      name: json['name'] as String,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      company: json['company'] as String?,
      jobTitle: json['jobtitle'] as String?,
      profilePicture: json['profile_picture'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'jobtitle': jobTitle,
      'profile_picture': profilePicture,
    };
  }
}

class GuestType {
  final int id;
  final String name;
  final String? description;
  final String? color;

  const GuestType({
    required this.id,
    required this.name,
    this.description,
    this.color,
  });

  factory GuestType.fromJson(Map<String, dynamic> json) {
    return GuestType(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      color: json['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'color': color,
    };
  }
}

class Attendee {
  final int id;
  final int eventId;
  final int guestId;
  final int? guestTypeId;
  final Guest guest;
  final GuestType? guestType;
  final bool checkedIn;
  final DateTime? checkInTime;
  final int? checkedInBy;
  final String? checkInLocation;
  final String? qrCode;

  const Attendee({
    required this.id,
    required this.eventId,
    required this.guestId,
    this.guestTypeId,
    required this.guest,
    this.guestType,
    required this.checkedIn,
    this.checkInTime,
    this.checkedInBy,
    this.checkInLocation,
    this.qrCode,
  });

  factory Attendee.fromJson(Map<String, dynamic> json) {
    return Attendee(
      id: json['id'] as int,
      eventId: json['event_id'] as int,
      guestId: json['guest_id'] as int,
      guestTypeId: json['guest_type_id'] as int?,
      guest: Guest.fromJson(json['guest'] as Map<String, dynamic>),
      guestType: json['guest_type'] != null
          ? GuestType.fromJson(json['guest_type'] as Map<String, dynamic>)
          : null,
      checkedIn: json['checked_in'] as bool? ?? false,
      checkInTime: json['check_in_time'] != null
          ? DateTime.parse(json['check_in_time'] as String)
          : null,
      checkedInBy: json['checked_in_by'] as int?,
      checkInLocation: json['check_in_location'] as String?,
      qrCode: json['qr_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_id': eventId,
      'guest_id': guestId,
      'guest_type_id': guestTypeId,
      'guest': guest.toJson(),
      'guest_type': guestType?.toJson(),
      'checked_in': checkedIn,
      'check_in_time': checkInTime?.toIso8601String(),
      'checked_in_by': checkedInBy,
      'check_in_location': checkInLocation,
      'qr_code': qrCode,
    };
  }

  String get displayName => guest.name;
  String get displayCompany => guest.company ?? '';
  String get displayJobTitle => guest.jobTitle ?? '';
  String get displayGuestType => guestType?.name ?? 'Guest';

  String get formattedCheckInTime {
    if (checkInTime == null) return '';
    return '${checkInTime!.hour.toString().padLeft(2, '0')}:${checkInTime!.minute.toString().padLeft(2, '0')}';
  }

  @override
  String toString() {
    return 'Attendee(id: $id, name: ${guest.name}, checkedIn: $checkedIn)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Attendee && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
