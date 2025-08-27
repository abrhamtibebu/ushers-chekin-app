import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/attendee.dart';

part 'attendee_model.g.dart';

@JsonSerializable()
class AttendeeModel extends Attendee {
  const AttendeeModel({
    required super.id,
    required super.eventId,
    required super.guestName,
    super.guestEmail,
    super.company,
    required super.guestType,
    required super.checkedIn,
    super.checkInTime,
    super.checkInLocation,
    super.qrCode,
  });

  factory AttendeeModel.fromJson(Map<String, dynamic> json) {
    final guest = json['guest'] as Map<String, dynamic>?;
    final guestType = json['guest_type'] as Map<String, dynamic>?;
    
    return AttendeeModel(
      id: json['id'] as int,
      eventId: json['event_id'] as int,
      guestName: guest?['name'] as String? ?? 'Unknown Guest',
      guestEmail: guest?['email'] as String?,
      company: guest?['company'] as String?,
      guestType: guestType?['name'] as String? ?? 'Guest',
      checkedIn: (json['checked_in'] as bool?) ?? false,
      checkInTime: json['check_in_time'] != null 
          ? DateTime.parse(json['check_in_time'] as String) 
          : null,
      checkInLocation: json['check_in_location'] as String?,
      qrCode: json['qr_code'] as String?,
    );
  }

  Map<String, dynamic> toJson() => _$AttendeeModelToJson(this);

  factory AttendeeModel.fromEntity(Attendee attendee) {
    return AttendeeModel(
      id: attendee.id,
      eventId: attendee.eventId,
      guestName: attendee.guestName,
      guestEmail: attendee.guestEmail,
      company: attendee.company,
      guestType: attendee.guestType,
      checkedIn: attendee.checkedIn,
      checkInTime: attendee.checkInTime,
      checkInLocation: attendee.checkInLocation,
      qrCode: attendee.qrCode,
    );
  }

  Attendee toEntity() {
    return Attendee(
      id: id,
      eventId: eventId,
      guestName: guestName,
      guestEmail: guestEmail,
      company: company,
      guestType: guestType,
      checkedIn: checkedIn,
      checkInTime: checkInTime,
      checkInLocation: checkInLocation,
      qrCode: qrCode,
    );
  }
}
