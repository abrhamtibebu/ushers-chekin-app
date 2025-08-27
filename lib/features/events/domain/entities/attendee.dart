import 'package:equatable/equatable.dart';

class Attendee extends Equatable {
  final int id;
  final int eventId;
  final String guestName;
  final String? guestEmail;
  final String? company;
  final String guestType;
  final bool checkedIn;
  final DateTime? checkInTime;
  final String? checkInLocation;
  final String? qrCode;

  const Attendee({
    required this.id,
    required this.eventId,
    required this.guestName,
    this.guestEmail,
    this.company,
    required this.guestType,
    required this.checkedIn,
    this.checkInTime,
    this.checkInLocation,
    this.qrCode,
  });

  @override
  List<Object?> get props => [
        id,
        eventId,
        guestName,
        guestEmail,
        company,
        guestType,
        checkedIn,
        checkInTime,
        checkInLocation,
        qrCode,
      ];

  @override
  String toString() {
    return 'Attendee(id: $id, name: $guestName, checkedIn: $checkedIn)';
  }
}
